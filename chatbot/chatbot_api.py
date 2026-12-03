
import json
import re
import numpy as np
import tensorflow as tf

from pathlib import Path


# ============================================================
# DIAGNOVA AI - LOCAL TENSORFLOW LITE CHATBOT
# No Flask | No External API | No Internet Required
# ============================================================

BASE_DIR = Path(__file__).resolve().parent

MODEL_PATH = BASE_DIR / "chatbot_model.tflite"
VOCAB_PATH = BASE_DIR / "chatbot_vocab.json"
LABELS_PATH = BASE_DIR / "chatbot_labels.json"
RESPONSES_PATH = BASE_DIR / "chatbot_responses.json"

# Minimum confidence for accepting a prediction
CONFIDENCE_THRESHOLD = 0.55


# ============================================================
# LOAD TRAINED FILES
# ============================================================

print("\nLoading Diagnova AI TFLite Chatbot...")

for file_path in [
    MODEL_PATH,
    VOCAB_PATH,
    LABELS_PATH,
    RESPONSES_PATH
]:
    if not file_path.exists():
        raise FileNotFoundError(
            f"Required chatbot file not found: {file_path}"
        )

with open(VOCAB_PATH, "r", encoding="utf-8") as file:
    vocabulary = json.load(file)

with open(LABELS_PATH, "r", encoding="utf-8") as file:
    labels = json.load(file)

with open(RESPONSES_PATH, "r", encoding="utf-8") as file:
    responses = json.load(file)


# Word-to-index mapping
word_to_index = {
    word: index
    for index, word in enumerate(vocabulary)
}


# ============================================================
# LOAD TFLITE MODEL
# ============================================================

interpreter = tf.lite.Interpreter(
    model_path=str(MODEL_PATH)
)

interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

print("TFLite model loaded successfully!")
print("Vocabulary size:", len(vocabulary))
print("Total intents:", len(labels))


# ============================================================
# TEXT PREPROCESSING
# Must match the training tokenizer
# ============================================================

def tokenize(text):
    return re.findall(r"[a-z]+", text.lower())


# ============================================================
# CONVERT MESSAGE TO BAG-OF-WORDS
# ============================================================

def prepare_input(message):

    words = tokenize(message)

    input_vector = np.zeros(
        (1, len(vocabulary)),
        dtype=np.float32
    )

    recognized_words = []

    for word in words:

        if word in word_to_index:

            index = word_to_index[word]

            input_vector[0, index] = 1.0

            recognized_words.append(word)

    return input_vector, recognized_words


# ============================================================
# PREDICT USER MESSAGE
# ============================================================

def get_chatbot_response(user_message):

    user_message = user_message.strip()

    if not user_message:
        return {
            "intent": "unknown_or_unclear",
            "confidence": 0.0,
            "response": "Please enter a message so I can help you."
        }

    # Prepare numerical input
    input_vector, recognized_words = prepare_input(
        user_message
    )

    # Unknown message protection
    if not recognized_words:

        possible_responses = responses.get(
            "unknown_or_unclear",
            ["Please explain your health question in more detail."]
        )

        return {
            "intent": "unknown_or_unclear",
            "confidence": 0.0,
            "response": possible_responses[0]
        }

    # Run TFLite inference
    interpreter.set_tensor(
        input_details[0]["index"],
        input_vector
    )

    interpreter.invoke()

    predictions = interpreter.get_tensor(
        output_details[0]["index"]
    )

    probabilities = predictions[0]

    predicted_index = int(np.argmax(probabilities))

    confidence = float(probabilities[predicted_index])

    predicted_intent = labels[predicted_index]

    # Confidence threshold
    if confidence < CONFIDENCE_THRESHOLD:

        predicted_intent = "unknown_or_unclear"

    # Select response
    possible_responses = responses.get(
        predicted_intent,
        responses.get(
            "unknown_or_unclear",
            ["I could not understand your question. Please explain it differently."]
        )
    )

    response = np.random.choice(possible_responses)

    return {
        "intent": predicted_intent,
        "confidence": round(confidence, 4),
        "response": str(response)
    }


# ============================================================
# LOCAL TESTING
# ============================================================

if __name__ == "__main__":

    print("\n====================================")
    print(" DIAGNOVA AI CHATBOT")
    print(" TensorFlow Lite Local Testing")
    print("====================================")

    print("Type 'exit' to stop.\n")

    while True:

        user_message = input("You: ")

        if user_message.lower().strip() in [
            "exit",
            "quit",
            "stop"
        ]:
            print("Diagnova AI: Allah Hafiz! Stay healthy.")
            break

        result = get_chatbot_response(user_message)

        print("\nDiagnova AI:", result["response"])
        print("Intent:", result["intent"])
        print("Confidence:", result["confidence"])
        print()
