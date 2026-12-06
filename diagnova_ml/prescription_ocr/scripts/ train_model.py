
import json
import numpy as np
import pandas as pd
import tensorflow as tf

from pathlib import Path
from PIL import Image

# =====================================================
# PATHS AND SETTINGS
# =====================================================

SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parent
DATASET_DIR = PROJECT_DIR / "dataset"
PROCESSED_DIR = DATASET_DIR / "processed"
OUTPUT_DIR = PROJECT_DIR / "output"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

IMAGE_HEIGHT = 64
IMAGE_WIDTH = 512
BATCH_SIZE = 16
EPOCHS = 30
LEARNING_RATE = 0.001

# =====================================================
# LOAD DATASET
# =====================================================

def resolve_image_path(image_value, split):
    raw_path = Path(str(image_value))

    candidates = [
        raw_path,
        PROCESSED_DIR / split / raw_path,
        PROCESSED_DIR / split / raw_path.name,
    ]

    for candidate in candidates:
        if candidate.is_file():
            return candidate

    raise FileNotFoundError(
        f"Image not found: {image_value}\n"
        f"Expected inside: {PROCESSED_DIR / split}"
    )


def load_split(split):
    csv_path = PROCESSED_DIR / f"{split}.csv"

    if not csv_path.exists():
        raise FileNotFoundError(f"CSV not found: {csv_path}")

    dataframe = pd.read_csv(csv_path)

    if not {"image", "text"}.issubset(dataframe.columns):
        raise ValueError(
            f"{csv_path.name} must contain image,text columns"
        )

    images = []
    texts = []

    for _, row in dataframe.iterrows():
        image_path = resolve_image_path(row["image"], split)

        with Image.open(image_path) as image:
            image = image.convert("L")
            image = image.resize(
                (IMAGE_WIDTH, IMAGE_HEIGHT),
                Image.Resampling.LANCZOS
            )

            array = np.asarray(image, dtype=np.float32) / 255.0

        images.append(array[..., np.newaxis])
        texts.append(str(row["text"]))

    return np.asarray(images, dtype=np.float32), texts


# =====================================================
# CHARACTER VOCABULARY
# =====================================================

def create_vocabulary(texts):
    characters = sorted(set("".join(texts)))

    if not characters:
        raise ValueError("No characters found in training data.")

    char_to_num = {
        character: index
        for index, character in enumerate(characters)
    }

    return characters, char_to_num


def encode_texts(texts, char_to_num, max_length):
    encoded = np.full(
        (len(texts), max_length),
        -1,
        dtype=np.int32
    )

    lengths = []

    for index, text in enumerate(texts):
        try:
            sequence = [char_to_num[char] for char in text]
        except KeyError as error:
            raise ValueError(
                f"Unknown character in text: {error}"
            )

        if len(sequence) > max_length:
            raise ValueError("Text exceeds maximum label length.")

        encoded[index, :len(sequence)] = sequence
        lengths.append(len(sequence))

    return encoded, np.asarray(lengths, dtype=np.int32)


# =====================================================
# OCR MODEL: CNN + BiLSTM
# =====================================================

def build_ocr_model(number_of_characters):
    inputs = tf.keras.Input(
        shape=(IMAGE_HEIGHT, IMAGE_WIDTH, 1),
        name="image"
    )

    x = tf.keras.layers.Conv2D(
        32, 3, strides=(2, 2), padding="same",
        activation="relu"
    )(inputs)

    x = tf.keras.layers.BatchNormalization()(x)

    x = tf.keras.layers.Conv2D(
        64, 3, strides=(2, 2), padding="same",
        activation="relu"
    )(x)

    x = tf.keras.layers.BatchNormalization()(x)

    x = tf.keras.layers.Conv2D(
        128, 3, strides=(2, 1), padding="same",
        activation="relu"
    )(x)

    x = tf.keras.layers.BatchNormalization()(x)

    x = tf.keras.layers.Conv2D(
        128, 3, strides=(2, 1), padding="same",
        activation="relu"
    )(x)

    # Shape becomes: (batch, 128 time steps, 4 * 128 features)
    x = tf.keras.layers.Permute((2, 1, 3))(x)

    x = tf.keras.layers.Reshape((128, 512))(x)

    x = tf.keras.layers.Bidirectional(
        tf.keras.layers.LSTM(128, return_sequences=True)
    )(x)

    x = tf.keras.layers.Bidirectional(
        tf.keras.layers.LSTM(128, return_sequences=True)
    )(x)

    # Last class is reserved for the CTC blank token.
    outputs = tf.keras.layers.Dense(
        number_of_characters + 1,
        name="character_logits"
    )(x)

    return tf.keras.Model(inputs, outputs, name="DiagnovaOCR")


# =====================================================
# CTC TRAINING MODEL
# =====================================================

class CTCTrainer(tf.keras.Model):

    def __init__(self, recognizer, **kwargs):
        super().__init__(**kwargs)
        self.recognizer = recognizer
        self.loss_tracker = tf.keras.metrics.Mean(name="loss")

    @property
    def metrics(self):
        return [self.loss_tracker]

    def call(self, images, training=False):
        return self.recognizer(images, training=training)

    def calculate_loss(self, images, labels, label_lengths, training):
        logits = self(images, training=training)

        batch_size = tf.shape(logits)[0]
        time_steps = tf.shape(logits)[1]

        logit_lengths = tf.fill(
            [batch_size],
            time_steps
        )

        losses = tf.nn.ctc_loss(
            labels=labels,
            logits=logits,
            label_length=label_lengths,
            logit_length=logit_lengths,
            logits_time_major=False,
            blank_index=tf.shape(logits)[-1] - 1
        )

        return tf.reduce_mean(losses)

    def train_step(self, data):
        images, labels, label_lengths = data

        with tf.GradientTape() as tape:
            loss = self.calculate_loss(
                images, labels, label_lengths, True
            )

        gradients = tape.gradient(
            loss, self.trainable_variables
        )

        self.optimizer.apply_gradients(
            zip(gradients, self.trainable_variables)
        )

        self.loss_tracker.update_state(loss)
        return {"loss": self.loss_tracker.result()}

    def test_step(self, data):
        images, labels, label_lengths = data

        loss = self.calculate_loss(
            images, labels, label_lengths, False
        )

        self.loss_tracker.update_state(loss)
        return {"loss": self.loss_tracker.result()}


# =====================================================
# MAIN TRAINING
# =====================================================

def main():
    print("\n===================================")
    print(" DIAGNOVA PRESCRIPTION OCR TRAINING")
    print("===================================\n")

    print("Loading training data...")
    train_images, train_texts = load_split("train")

    print("Loading validation data...")
    val_images, val_texts = load_split("validation")

    characters, char_to_num = create_vocabulary(train_texts)

    max_length = max(len(text) for text in train_texts)

    train_labels, train_lengths = encode_texts(
        train_texts, char_to_num, max_length
    )

    val_labels, val_lengths = encode_texts(
        val_texts, char_to_num, max_length
    )

    vocabulary_path = OUTPUT_DIR / "characters.json"

    with open(vocabulary_path, "w", encoding="utf-8") as file:
        json.dump(
            {
                "characters": characters,
                "blank_index": len(characters),
                "image_height": IMAGE_HEIGHT,
                "image_width": IMAGE_WIDTH
            },
            file,
            ensure_ascii=False,
            indent=2
        )

    train_dataset = tf.data.Dataset.from_tensor_slices(
        (train_images, train_labels, train_lengths)
    )

    train_dataset = (
        train_dataset
        .shuffle(len(train_images))
        .batch(BATCH_SIZE)
        .prefetch(tf.data.AUTOTUNE)
    )

    val_dataset = (
        tf.data.Dataset.from_tensor_slices(
            (val_images, val_labels, val_lengths)
        )
        .batch(BATCH_SIZE)
        .prefetch(tf.data.AUTOTUNE)
    )

    recognizer = build_ocr_model(len(characters))

    trainer = CTCTrainer(recognizer)

    trainer.compile(
        optimizer=tf.keras.optimizers.Adam(
            learning_rate=LEARNING_RATE
        )
    )

    recognizer.summary()

    callbacks = [
        tf.keras.callbacks.EarlyStopping(
            monitor="val_loss",
            patience=5,
            restore_best_weights=True
        ),
        tf.keras.callbacks.ReduceLROnPlateau(
            monitor="val_loss",
            factor=0.5,
            patience=2,
            min_lr=0.00001
        )
    ]

    print("\nStarting training...\n")

    trainer.fit(
        train_dataset,
        validation_data=val_dataset,
        epochs=EPOCHS,
        callbacks=callbacks
    )

    model_path = OUTPUT_DIR / "prescription_ocr_model.keras"

    recognizer.save(model_path)

    print("\n===================================")
    print(" TRAINING COMPLETED")
    print("===================================")
    print("Model:", model_path)
    print("Characters:", vocabulary_path)
    print("Vocabulary size:", len(characters))


if __name__ == "__main__":
    main()
