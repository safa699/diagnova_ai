
import json
import re
import random
from pathlib import Path

import numpy as np
import tensorflow as tf
from tensorflow import keras
from tensorflow.keras import layers


# Current chatbot folder
BASE_DIR = Path(__file__).resolve().parent

# Existing dataset
DATASET_PATH = BASE_DIR / "chatbot_dataset.json"

# New TFLite output files
MODEL_PATH = BASE_DIR / "chatbot_model.tflite"
VOCAB_PATH = BASE_DIR / "chatbot_vocab.json"
LABELS_PATH = BASE_DIR / "chatbot_labels.json"
RESPONSES_PATH = BASE_DIR / "chatbot_responses.json"


def tokenize(text):
    """Convert text into lowercase words."""
    return re.findall(r"[a-z]+", text.lower())


def train_chatbot():
    print("Loading Diagnova AI chatbot dataset...")

    with open(DATASET_PATH, "r", encoding="utf-8") as file:
        dataset = json.load(file)

    training_sentences = []
    training_labels = []
    responses = {}

    # Read existing intents and patterns
    for intent in dataset["intents"]:
        tag = intent["tag"]

        responses[tag] = intent["responses"]

        for pattern in intent["patterns"]:
            training_sentences.append(pattern)
            training_labels.append(tag)

    if not training_sentences:
        raise ValueError("Chatbot dataset contains no training patterns.")

    # Create vocabulary from dataset
    vocabulary = sorted({
        word
        for sentence in training_sentences
        for word in tokenize(sentence)
    })

    if not vocabulary:
        raise ValueError("Could not create chatbot vocabulary.")

    # Save vocabulary
    with open(VOCAB_PATH, "w", encoding="utf-8") as file:
        json.dump(vocabulary, file, indent=4)

    # Create intent labels
    labels = sorted(responses.keys())

    with open(LABELS_PATH, "w", encoding="utf-8") as file:
        json.dump(labels, file, indent=4)

    # Save responses
    with open(RESPONSES_PATH, "w", encoding="utf-8") as file:
        json.dump(responses, file, indent=4)

    # Word to index mapping
    word_to_index = {
        word: index
        for index, word in enumerate(vocabulary)
    }

    label_to_index = {
        label: index
        for index, label in enumerate(labels)
    }

    # Convert sentences into bag-of-words vectors
    X = np.zeros(
        (len(training_sentences), len(vocabulary)),
        dtype=np.float32
    )

    for row, sentence in enumerate(training_sentences):
        for word in tokenize(sentence):
            if word in word_to_index:
                X[row, word_to_index[word]] = 1.0

    # Convert intent names into numerical labels
    y = np.array(
        [label_to_index[label] for label in training_labels],
        dtype=np.int32
    )

    print("Training examples:", len(training_sentences))
    print("Vocabulary size:", len(vocabulary))
    print("Total intents:", len(labels))

    # Build TensorFlow model
    model = keras.Sequential([
        keras.Input(shape=(len(vocabulary),), dtype=tf.float32),

        layers.Dense(64, activation="relu"),
        layers.Dropout(0.2),

        layers.Dense(32, activation="relu"),

        layers.Dense(len(labels), activation="softmax")
    ])

    model.compile(
        optimizer="adam",
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"]
    )

    print("Training TensorFlow chatbot model...")

    model.fit(
        X,
        y,
        epochs=150,
        batch_size=8,
        verbose=1
    )

    # Convert TensorFlow model to TFLite
    print("Converting model to TFLite...")

    converter = tf.lite.TFLiteConverter.from_keras_model(model)

    tflite_model = converter.convert()

    # Save TFLite model
    with open(MODEL_PATH, "wb") as file:
        file.write(tflite_model)

    print("\nChatbot TFLite training completed!")
    print("Model:", MODEL_PATH)
    print("Vocabulary:", VOCAB_PATH)
    print("Labels:", LABELS_PATH)
    print("Responses:", RESPONSES_PATH)


if __name__ == "__main__":
    random.seed(42)
    np.random.seed(42)
    tf.random.set_seed(42)

    train_chatbot()
