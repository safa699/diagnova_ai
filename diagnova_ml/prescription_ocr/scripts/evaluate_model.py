
import json
import numpy as np
import pandas as pd
import tensorflow as tf

from pathlib import Path
from PIL import Image


SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parent
DATASET_DIR = PROJECT_DIR / "dataset"
PROCESSED_DIR = DATASET_DIR / "processed"
OUTPUT_DIR = PROJECT_DIR / "output"

MODEL_PATH = OUTPUT_DIR / "prescription_ocr_model.keras"
VOCAB_PATH = OUTPUT_DIR / "characters.json"

IMAGE_HEIGHT = 64
IMAGE_WIDTH = 512
BATCH_SIZE = 16


def resolve_image_path(image_value):
    raw_path = Path(str(image_value))

    candidates = [
        raw_path,
        PROCESSED_DIR / "test" / raw_path,
        PROCESSED_DIR / "test" / raw_path.name,
    ]

    for candidate in candidates:
        if candidate.is_file():
            return candidate

    raise FileNotFoundError(f"Test image not found: {image_value}")


def load_test_data():
    csv_path = PROCESSED_DIR / "test.csv"

    if not csv_path.exists():
        raise FileNotFoundError(f"Test CSV missing: {csv_path}")

    dataframe = pd.read_csv(csv_path)

    images = []
    actual_texts = []

    for _, row in dataframe.iterrows():
        path = resolve_image_path(row["image"])

        with Image.open(path) as image:
            image = image.convert("L")
            image = image.resize(
                (IMAGE_WIDTH, IMAGE_HEIGHT),
                Image.Resampling.LANCZOS
            )
            array = np.asarray(image, dtype=np.float32) / 255.0

        images.append(array[..., np.newaxis])
        actual_texts.append(str(row["text"]))

    return np.asarray(images, dtype=np.float32), actual_texts


def edit_distance(first, second):
    previous = list(range(len(second) + 1))

    for i, char_a in enumerate(first, start=1):
        current = [i]

        for j, char_b in enumerate(second, start=1):
            insert_cost = current[j - 1] + 1
            delete_cost = previous[j] + 1
            replace_cost = previous[j - 1] + (char_a != char_b)

            current.append(
                min(insert_cost, delete_cost, replace_cost)
            )

        previous = current

    return previous[-1]


def decode_predictions(logits, characters):
    log_probabilities = tf.nn.log_softmax(logits, axis=-1)

    batch_size = tf.shape(logits)[0]
    time_steps = tf.shape(logits)[1]

    input_lengths = tf.fill([batch_size], time_steps)

    decoded, _ = tf.nn.ctc_greedy_decoder(
        inputs=tf.transpose(log_probabilities, [1, 0, 2]),
        sequence_length=input_lengths
    )

    sparse = decoded[0]

    results = [""] * int(batch_size.numpy())

    for index, value in zip(
        sparse.indices.numpy(),
        sparse.values.numpy()
    ):
        batch_index = int(index[0])
        character_index = int(value)

        if 0 <= character_index < len(characters):
            results[batch_index] += characters[character_index]

    return results


def main():
    print("\n===================================")
    print(" DIAGNOVA OCR MODEL EVALUATION")
    print("===================================\n")

    if not MODEL_PATH.exists():
        raise FileNotFoundError(
            "Trained model not found. Run train_model.py first."
        )

    if not VOCAB_PATH.exists():
        raise FileNotFoundError(
            "characters.json not found. Train the model first."
        )

    with open(VOCAB_PATH, "r", encoding="utf-8") as file:
        vocabulary = json.load(file)

    characters = vocabulary["characters"]

    model = tf.keras.models.load_model(
        MODEL_PATH,
        compile=False
    )

    test_images, actual_texts = load_test_data()

    predictions = []

    for start in range(0, len(test_images), BATCH_SIZE):
        batch = test_images[start:start + BATCH_SIZE]

        logits = model.predict(batch, verbose=0)
        predictions.extend(
            decode_predictions(logits, characters)
        )

    total_character_errors = 0
    total_characters = 0

    total_word_errors = 0
    total_words = 0

    results = []

    for actual, predicted in zip(actual_texts, predictions):
        char_errors = edit_distance(actual, predicted)

        actual_words = actual.split()
        predicted_words = predicted.split()

        word_errors = edit_distance(
            actual_words,
            predicted_words
        )

        total_character_errors += char_errors
        total_characters += len(actual)

        total_word_errors += word_errors
        total_words += len(actual_words)

        results.append({
            "actual_text": actual,
            "predicted_text": predicted,
            "character_errors": char_errors,
            "word_errors": word_errors
        })

    cer = (
        total_character_errors / total_characters
        if total_characters else 0
    )

    wer = (
        total_word_errors / total_words
        if total_words else 0
    )

    result_path = OUTPUT_DIR / "evaluation_results.csv"

    pd.DataFrame(results).to_csv(
        result_path,
        index=False,
        encoding="utf-8-sig"
    )

    print("Test samples:", len(actual_texts))
    print(f"Character Error Rate (CER): {cer:.4f} ({cer * 100:.2f}%)")
    print(f"Word Error Rate (WER): {wer:.4f} ({wer * 100:.2f}%)")

    print("\nSample predictions:")
    for actual, predicted in list(zip(actual_texts, predictions))[:10]:
        print("\nActual:    ", actual)
        print("Predicted: ", predicted)

    print("\nResults saved to:", result_path)


if __name__ == "__main__":
    main()
