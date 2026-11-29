
import json
import joblib
from pathlib import Path

from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression


# Folder containing this Python file
BASE_DIR = Path(__file__).resolve().parent

DATASET_PATH = Path(r"C:\Users\safa\AndroidStudioProjects\Diagnova_ai\chatbot\chatbot_dataset.json")

print("Python file location:", BASE_DIR)
print("Dataset file location:", DATASET_PATH)
print("Dataset exists:", DATASET_PATH.exists())

# Output model files
MODEL_PATH = BASE_DIR / "chatbot_model.pkl"
RESPONSES_PATH = BASE_DIR / "chatbot_responses.pkl"


def train_chatbot():
    print("Loading chatbot dataset...")

    with open(DATASET_PATH, "r", encoding="utf-8") as file:
        dataset = json.load(file)

    training_sentences = []
    training_labels = []
    responses = {}

    # Prepare training data
    for intent in dataset["intents"]:
        tag = intent["tag"]

        responses[tag] = intent["responses"]

        for pattern in intent["patterns"]:
            training_sentences.append(pattern)
            training_labels.append(tag)

    print("Total training examples:", len(training_sentences))
    print("Total intents:", len(responses))

    # Convert text into numerical features
    vectorizer = TfidfVectorizer(
        lowercase=True,
        ngram_range=(1, 2)
    )

    X = vectorizer.fit_transform(training_sentences)

    # Train intent classification model
    model = LogisticRegression(
        max_iter=1000,
        class_weight="balanced"
    )

    model.fit(X, training_labels)

    # Save trained model and vectorizer together
    joblib.dump(
        {
            "model": model,
            "vectorizer": vectorizer
        },
        MODEL_PATH
    )

    # Save chatbot responses separately
    joblib.dump(responses, RESPONSES_PATH)

    print("\nChatbot training completed successfully!")
    print("Model saved at:", MODEL_PATH)
    print("Responses saved at:", RESPONSES_PATH)


if __name__ == "__main__":
    train_chatbot()
