
import os
import json
import numpy as np
import pandas as pd
import tensorflow as tf

from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix


# ==================================================
# 1. CONFIGURATION
# ==================================================

DATASET_FILE = "symptoms_dataset.csv"

MODEL_FILE = "symptom_model.keras"
TFLITE_FILE = "symptom_model.tflite"

LABELS_FILE = "symptom_labels.json"
FEATURES_FILE = "symptom_features.json"

EPOCHS = 60
BATCH_SIZE = 4

RANDOM_STATE = 42

tf.keras.utils.set_random_seed(RANDOM_STATE)


# ==================================================
# 2. EXPECTED SYMPTOM FEATURES
# ==================================================

EXPECTED_FEATURES = [
    "fever",
    "cough",
    "headache",
    "sore_throat",
    "runny_nose",
    "fatigue",
    "nausea",
    "body_pain"
]


# ==================================================
# 3. LOAD DATASET
# ==================================================

print("\nLoading symptom dataset...")

if not os.path.exists(DATASET_FILE):
    raise FileNotFoundError(
        f"{DATASET_FILE} not found. "
        "Place the CSV in the same folder as this script."
    )

df = pd.read_csv(DATASET_FILE)

if "condition" not in df.columns:
    raise ValueError(
        "Dataset must contain a 'condition' column."
    )

missing_features = [
    feature for feature in EXPECTED_FEATURES
    if feature not in df.columns
]

if missing_features:
    raise ValueError(
        f"Missing symptom columns: {missing_features}"
    )

df = df[EXPECTED_FEATURES + ["condition"]]

if df.isnull().values.any():
    raise ValueError(
        "Dataset contains missing values. "
        "Please correct the CSV first."
    )

if df["condition"].astype(str).str.strip().eq("").any():
    raise ValueError(
        "Dataset contains an empty condition label."
    )

features = EXPECTED_FEATURES

X = df[features].astype("float32").values

if not np.isin(X, [0, 1]).all():
    raise ValueError(
        "Symptom values must only be 0 or 1."
    )

labels = sorted(
    df["condition"].astype(str).unique().tolist()
)

if len(labels) < 2:
    raise ValueError(
        "At least two condition classes are required."
    )

label_to_id = {
    label: index
    for index, label in enumerate(labels)
}

y = (
    df["condition"]
    .astype(str)
    .map(label_to_id)
    .values
    .astype("int32")
)


# ==================================================
# 4. DISPLAY DATASET INFORMATION
# ==================================================

print("\n========== DATASET INFORMATION ==========")

print("Total records:", len(df))
print("Total symptoms:", len(features))
print("Total conditions:", len(labels))

print("\nSymptom features:")
for feature in features:
    print("-", feature)

print("\nCondition labels:")
for label in labels:
    print("-", label)

print("\nRecords per condition:")
print(df["condition"].value_counts())


# ==================================================
# 5. CHECK DATASET SIZE
# ==================================================

class_counts = df["condition"].value_counts()

if class_counts.min() < 2:
    raise ValueError(
        "Every condition must have at least 2 records "
        "for stratified splitting."
    )

if len(df) < 30:
    print("\nWARNING:")
    print(
        "Dataset is very small. "
        "Model results may not be reliable."
    )


# ==================================================
# 6. TRAIN / TEST SPLIT
# ==================================================

print("\nSplitting dataset into training and testing data...")

X_train, X_test, y_train, y_test = train_test_split(
    X,
    y,
    test_size=0.33,
    random_state=RANDOM_STATE,
    stratify=y
)

print("\nTraining records:", len(X_train))
print("Testing records:", len(X_test))


# ==================================================
# 7. BUILD MODEL
# ==================================================

def build_model():

    model = tf.keras.Sequential([

        tf.keras.layers.Input(
            shape=(len(features),),
            name="symptoms"
        ),

        tf.keras.layers.Dense(
            16,
            activation="relu"
        ),

        tf.keras.layers.Dropout(0.15),

        tf.keras.layers.Dense(
            8,
            activation="relu"
        ),

        tf.keras.layers.Dense(
            len(labels),
            activation="softmax",
            name="condition_probabilities"
        )
    ])

    model.compile(
        optimizer=tf.keras.optimizers.Adam(
            learning_rate=0.001
        ),

        loss="sparse_categorical_crossentropy",

        metrics=["accuracy"]
    )

    return model


# ==================================================
# 8. TRAIN EVALUATION MODEL
# ==================================================

print("\nBuilding evaluation model...")

evaluation_model = build_model()

evaluation_model.summary()

print("\nTraining evaluation model...")

evaluation_model.fit(
    X_train,
    y_train,
    epochs=EPOCHS,
    batch_size=BATCH_SIZE,
    shuffle=True,
    verbose=1
)


# ==================================================
# 9. EVALUATE ON TEST DATA
# ==================================================

print("\n========== MODEL EVALUATION ==========")

test_loss, test_accuracy = evaluation_model.evaluate(
    X_test,
    y_test,
    verbose=0
)

print("Test Loss:", round(float(test_loss), 4))

print(
    "Test Accuracy:",
    round(float(test_accuracy) * 100, 2),
    "%"
)

test_predictions = evaluation_model.predict(
    X_test,
    verbose=0
)

predicted_ids = np.argmax(
    test_predictions,
    axis=1
)

print("\nClassification Report:")

print(
    classification_report(
        y_test,
        predicted_ids,
        labels=list(range(len(labels))),
        target_names=labels,
        zero_division=0
    )
)

print("\nConfusion Matrix:")

print(
    confusion_matrix(
        y_test,
        predicted_ids,
        labels=list(range(len(labels)))
    )
)


# ==================================================
# 10. TRAIN FINAL MODEL ON ALL DATA
# ==================================================

print("\nTraining final model on complete dataset...")

final_model = build_model()

final_model.fit(
    X,
    y,
    epochs=EPOCHS,
    batch_size=BATCH_SIZE,
    shuffle=True,
    verbose=1
)


# ==================================================
# 11. SAVE KERAS MODEL
# ==================================================

final_model.save(MODEL_FILE)

print("\nKeras model saved:", MODEL_FILE)


# ==================================================
# 12. SAVE FEATURE NAMES
# ==================================================

with open(FEATURES_FILE, "w") as file:

    json.dump(
        features,
        file,
        indent=4
    )

print("Features saved:", FEATURES_FILE)


# ==================================================
# 13. SAVE CONDITION LABELS
# ==================================================

with open(LABELS_FILE, "w") as file:

    json.dump(
        labels,
        file,
        indent=4
    )

print("Labels saved:", LABELS_FILE)


# ==================================================
# 14. CONVERT TO TFLITE
# ==================================================

print("\nConverting model to TensorFlow Lite...")

converter = tf.lite.TFLiteConverter.from_keras_model(
    final_model
)

tflite_model = converter.convert()

with open(TFLITE_FILE, "wb") as file:

    file.write(tflite_model)

print("TFLite model saved:", TFLITE_FILE)


# ==================================================
# 15. TEST TFLITE MODEL
# ==================================================

print("\nTesting TFLite model...")

interpreter = tf.lite.Interpreter(
    model_path=TFLITE_FILE
)

interpreter.allocate_tensors()

input_details = interpreter.get_input_details()
output_details = interpreter.get_output_details()

test_input = X[:1].astype(np.float32)

interpreter.set_tensor(
    input_details[0]["index"],
    test_input
)

interpreter.invoke()

prediction = interpreter.get_tensor(
    output_details[0]["index"]
)

predicted_id = int(
    np.argmax(prediction[0])
)

predicted_label = labels[predicted_id]

score = float(
    prediction[0][predicted_id]
)

print("\nTFLite Test Successful!")

print("Predicted condition:", predicted_label)

print(
    "Model output score:",
    round(score * 100, 2),
    "%"
)


# ==================================================
# 16. FINAL STATUS
# ==================================================

print("\n========== TRAINING COMPLETE ==========")

print("Generated files:")

print("-", MODEL_FILE)
print("-", TFLITE_FILE)
print("-", LABELS_FILE)
print("-", FEATURES_FILE)

print("\nAll files generated successfully!")
