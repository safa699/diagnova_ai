
import random
import joblib
from pathlib import Path

from flask import Flask, request, jsonify


# Current chatbot folder
BASE_DIR = Path(__file__).resolve().parent

# Trained chatbot files
MODEL_PATH = BASE_DIR / "chatbot_model.pkl"
RESPONSES_PATH = BASE_DIR / "chatbot_responses.pkl"


# Flask application
app = Flask(__name__)


# Load trained chatbot model
print("Loading Diagnova AI chatbot model...")

model_data = joblib.load(MODEL_PATH)

model = model_data["model"]
vectorizer = model_data["vectorizer"]

responses = joblib.load(RESPONSES_PATH)

print("Chatbot model loaded successfully!")


@app.route("/")
def home():
    return jsonify({
        "message": "Diagnova AI Chatbot API is running"
    })


@app.route("/chat", methods=["POST"])
def chat():

    try:
        data = request.get_json()

        if not data or "message" not in data:
            return jsonify({
                "error": "Please provide a message"
            }), 400

        user_message = data["message"].strip()

        if not user_message:
            return jsonify({
                "error": "Message cannot be empty"
            }), 400

        # Convert user message into numerical features
        message_vector = vectorizer.transform([user_message])

        # Predict message intent
        predicted_intent = model.predict(message_vector)[0]

        # Get response for predicted intent
        possible_responses = responses.get(
            predicted_intent,
            ["Sorry, I could not understand your question."]
        )

        bot_response = random.choice(possible_responses)

        return jsonify({
            "intent": predicted_intent,
            "response": bot_response
        })

    except Exception as error:
        print("Chatbot error:", error)

        return jsonify({
            "error": "Something went wrong while processing your message."
        }), 500


if __name__ == "__main__":
    app.run(
        host="0.0.0.0",
        port=5001,
        debug=False
    )
