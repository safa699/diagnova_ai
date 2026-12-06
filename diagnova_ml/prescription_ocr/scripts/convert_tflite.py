
import json
import tensorflow as tf

from pathlib import Path


SCRIPT_DIR = Path(__file__).resolve().parent
PROJECT_DIR = SCRIPT_DIR.parent
OUTPUT_DIR = PROJECT_DIR / "output"

MODEL_PATH = OUTPUT_DIR / "prescription_ocr_model.keras"
VOCAB_PATH = OUTPUT_DIR / "characters.json"
TFLITE_PATH = OUTPUT_DIR / "prescription_ocr_model.tflite"


def main():
    print("\n===================================")
    print(" DIAGNOVA OCR TFLITE CONVERSION")
    print("===================================\n")

    if not MODEL_PATH.exists():
        raise FileNotFoundError(
            "Trained Keras model not found. Train the model first."
        )

    if not VOCAB_PATH.exists():
        raise FileNotFoundError(
            "characters.json not found. Train the model first."
        )

    with open(VOCAB_PATH, "r", encoding="utf-8") as file:
        vocabulary = json.load(file)

    print("Loading trained model...")
    model = tf.keras.models.load_model(
        MODEL_PATH,
        compile=False
    )

    print("Preparing TensorFlow Lite converter...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)

    converter.optimizations = [tf.lite.Optimize.DEFAULT]

    print("Converting model...")
    try:
        tflite_model = converter.convert()

    except Exception as error:
        print("\nBuilt-in conversion failed.")
        print("Trying TensorFlow Select Ops...")
        print("Reason:", error)

        converter.target_spec.supported_ops = [
            tf.lite.OpsSet.TFLITE_BUILTINS,
            tf.lite.OpsSet.SELECT_TF_OPS
        ]

        tflite_model = converter.convert()

        print(
            "\nWARNING: This conversion may require "
            "the Select TF Ops runtime in Flutter."
        )

    with open(TFLITE_PATH, "wb") as file:
        file.write(tflite_model)

    print("\n===================================")
    print(" CONVERSION COMPLETED")
    print("===================================")
    print("TFLite model:", TFLITE_PATH)
    print("Model size:", round(len(tflite_model) / (1024 * 1024), 2), "MB")
    print("Vocabulary:", VOCAB_PATH)
    print("Blank index:", vocabulary["blank_index"])
    print("Input size: 64 x 512 grayscale")
    print("Output: character logits")


if __name__ == "__main__":
    main()
