# 🩺 Diagnova AI
### Your Smart Healthcare Companion

**Diagnova AI** is a Flutter-based healthcare application designed to make basic healthcare assistance more accessible through Artificial Intelligence, symptom assessment, medical record management, appointment management, and an AI-powered health assistant.

The application combines **Flutter, Firebase, and custom offline machine learning models** to provide a smart and user-friendly healthcare experience.

---

## 📌 Table of Contents

- [About the Project](#-about-the-project)
- [Key Features](#-key-features)
- [AI and Machine Learning](#-ai-and-machine-learning)
- [Technology Stack](#-technology-stack)
- [Application Architecture](#-application-architecture)
- [Firebase Integration](#-firebase-integration)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Configuration](#-configuration)
- [Running the Application](#-running-the-application)
- [How AI Works](#-how-ai-works)
- [Future Improvements](#-future-improvements)
- [Important Disclaimer](#-important-disclaimer)
- [Developer](#-developer)

---

## 💡 About the Project

Diagnova AI aims to simplify everyday healthcare interactions by bringing essential health-related services into one mobile application.

Users can explore healthcare services, assess symptoms, manage medical records, interact with an AI health assistant, scan prescriptions, and manage appointments.

A key objective of this project is to integrate **custom machine learning models that can perform inference locally on the device**, rather than depending on external generative AI APIs for the core AI functionality.

The application uses Firebase for authentication and cloud-based data management.

---

## ✨ Key Features

### 1. 🔐 User Authentication
- User registration and login.
- Firebase Email/Password Authentication.
- Google Sign-In integration.
- Password visibility toggle.
- Forgot Password functionality.
- Google account and Email/Password provider linking.

### 2. 🏠 Home Dashboard
- Personalized healthcare dashboard.
- Quick Access section.
- Explore All Services.
- Favorites section for frequently used services.
- Health Overview with activity counts.
- Daily Health Tips.
- Firebase-connected dashboard information.

### 3. 🩺 AI Symptom Checker
- Interactive symptom selection.
- Symptom information review.
- AI-powered symptom assessment.
- Custom TensorFlow Lite model.
- Assessment result display.
- Prediction history integration with Firebase.

### 4. 🤖 AI Health Assistant
- AI-powered healthcare chatbot.
- Custom-trained chatbot model.
- Local model inference.
- Intent classification.
- Predefined response mapping.
- Chat history integration.
- Designed to provide healthcare-related information.

### 5. 📅 Appointment Management
- Appointment booking interface.
- Doctor-related appointment information.
- Appointment status management.
- Firebase Firestore integration.
- Patient-specific appointment records.

### 6. 📁 Medical Records
- Medical record management.
- Patient-specific record retrieval.
- Medical information management.
- Blood group information.
- Allergies and medication information.
- Medical conditions.
- Document upload support.

### 7. 💊 Prescription Scanner
- Prescription image selection and capture.
- Google ML Kit text recognition (OCR).
- Extracted prescription text processing.
- Medicine-related information handling.

### 8. 💚 Medicine Services
- Medicine catalogue.
- Medicine-related information.
- Medicine reminder functionality.

### 9. ⭐ Favorites
- Add and remove favorite services.
- Favorites stored in Cloud Firestore.
- Display saved services on the home dashboard.
- Persistent user-specific favorites.

### 10. 👤 User Profile
- User profile interface.
- Personal information management.
- Firebase Authentication integration.

---

## 🧠 AI and Machine Learning

One of the main objectives of Diagnova AI is to use custom machine learning models instead of relying entirely on third-party AI APIs.

The application includes two machine learning models:

### Symptom Assessment Model

**Model:** `symptom_model.tflite`

Supporting files:

- `symptom_labels.json`
- `symptom_features.json`

Purpose:
- Process selected symptom features.
- Perform local model inference.
- Generate an assessment classification.
- Return the corresponding result to the application.

### AI Chatbot Model

**Model:** `chatbot_model.tflite`

Supporting files:

- `chatbot_vocab.json`
- `chatbot_labels.json`
- `chatbot_responses.json`

Purpose:
- Process user messages.
- Use vocabulary-based text processing.
- Classify user intent.
- Map predicted labels to predefined responses.
- Provide responses without requiring an external AI API.

**Important:** The machine learning models perform local inference. Firebase-powered services, such as authentication and cloud data synchronization, still require an internet connection.

---

## 🛠 Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform mobile application development |
| Dart | Application programming language |
| Firebase Core | Firebase initialization |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Storage | File storage integration |
| Google Sign-In | Google authentication |
| LiteRT / TensorFlow Lite | On-device ML inference |
| Google ML Kit | Prescription text recognition |
| Image Picker | Image capture and selection |
| Path Provider | Local file and directory access |
| Shared Preferences | Local preferences |
| Supabase | Additional backend integration in the project |

---

## 🏗 Application Architecture

Diagnova AI follows a feature-oriented Flutter application structure.

The application separates screens, reusable widgets, constants, and supporting services to keep the code organized and maintainable.

### Main Components

- **Presentation Layer:** Flutter screens and UI components.
- **Authentication Layer:** Firebase Authentication and Google Sign-In.
- **Database Layer:** Cloud Firestore.
- **Machine Learning Layer:** Custom LiteRT models.
- **Image Processing Layer:** Image Picker and Google ML Kit.
- **Backend Integration:** Firebase and configured Supabase services.

---

## 🔥 Firebase Integration

Diagnova AI uses Firebase for authentication and cloud data management.

**Firebase Project ID:**

`diagnova-ai-4ce7d`

### Authentication Providers

- Email/Password
- Google Sign-In

### Firestore Data Organization

The project uses the following collections and paths:

| Collection / Path | Purpose |
|---|---|
| `users` | User profile information |
| `appointments` | Appointment records |
| `medical_records` | Patient medical records |
| `users/{uid}/prediction_history` | User symptom assessment history |
| `users/{uid}/favorites` | User's favorite services |

User-specific data is associated with the authenticated Firebase UID.

---

## 📂 Project Structure

The following is a high-level representation of the application organization. Individual files may vary as development continues.

```text
Diagnova_ai/
│
├── android/
├── ios/
├── web/
├── windows/
│
├── assets/
│   ├── models/
│   │   ├── symptom_model.tflite
│   │   ├── chatbot_model.tflite
│   │   ├── symptom_labels.json
│   │   ├── symptom_features.json
│   │   ├── chatbot_vocab.json
│   │   ├── chatbot_labels.json
│   │   └── chatbot_responses.json
│   │
│   └── icon/
│
├── lib/
│   ├── constants/
│   │   └── app_colors.dart
│   │
│   ├── screens/
│   │   ├── auth/
│   │   ├── home/
│   │   ├── appointments/
│   │   ├── medical/
│   │   └── ...
│   │
│   ├── widgets/
│   ├── services/
│   ├── data/
│   ├── firebase_options.dart
│   └── main.dart
│
├── test/
│
├── pubspec.yaml
└── README.md
```

---

## 🚀 Getting Started

Follow these instructions to run Diagnova AI locally.

### Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android Emulator or Physical Android Device
- Git
- Firebase Project

### 1. Clone the Repository

```bash
git clone https://github.com/safa699/Diagnova_ai.git
```

### 2. Navigate to the Project

```bash
cd Diagnova_ai
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure Firebase for your own Firebase project.

Make sure the application has the required Firebase configuration and that the required authentication providers are enabled.

### 5. Run the Application

```bash
flutter run
```

---

## ⚙️ Configuration

### Firebase Setup

1. Open the [Firebase Console](https://console.firebase.google.com/).
2. Create or select a Firebase project.
3. Register your Android application.
4. Configure the Android application package name.
5. Add the Firebase configuration file.
6. Enable Email/Password Authentication.
7. Enable Google Authentication.
8. Create a Cloud Firestore database.
9. Configure appropriate Firestore security rules.

### Google Sign-In Setup

For Google authentication:

- Enable Google as a Firebase Authentication provider.
- Configure the required SHA-1 and SHA-256 fingerprints.
- Verify the OAuth configuration.
- Test Google Sign-In on your Android device.

### Machine Learning Assets

Ensure that the required `.tflite` and JSON files are included in the configured Flutter assets and correctly referenced by the application.

---

## ▶️ Running the Application

Run the following commands from the project root:

```bash
flutter clean
flutter pub get
flutter analyze
flutter run
```

To build an Android APK:

```bash
flutter build apk --release
```

The generated APK can be found in:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 How AI Works

### Symptom Assessment Workflow

```text
User Selects Symptoms
         |
         v
Review Symptom Information
         |
         v
Feature Processing
         |
         v
Custom TFLite Model
         |
         v
Assessment Result
         |
         v
Save Prediction History
```

### Chatbot Workflow

```text
User Message
      |
      v
Text Preprocessing
      |
      v
Vocabulary Processing
      |
      v
Chatbot TFLite Model
      |
      v
Intent Classification
      |
      v
Response Mapping
      |
      v
Display AI Response
```

---

## 🔮 Future Improvements

Potential areas for further development include:

- Expanded doctor discovery and booking functionality.
- More comprehensive medical record management.
- Improved AI chatbot response coverage.
- Further training and evaluation of machine learning models.
- Enhanced prescription information extraction.
- Additional health analytics and reports.
- Improved application testing and performance.
- Expanded medicine reminder capabilities.

---

## ⚠️ Important Disclaimer

Diagnova AI is an educational and development project intended to demonstrate healthcare application development and machine learning integration.

The AI-generated symptom assessment and chatbot responses are informational only. They are not a substitute for professional medical diagnosis, treatment, or emergency medical care.

Always consult a qualified healthcare professional for medical concerns.

---

## 👩‍💻 Developer

**Safa Waseem**

BS Computer Science Student

**Interests:**
- Flutter Application Development
- Artificial Intelligence
- Machine Learning
- Backend Development
- UI/UX Design

### Connect With Me

- GitHub: [@safa699](https://github.com/safa699)
- LinkedIn: [Safa Waseem](https://www.linkedin.com/in/safa-waseem-b67417421/)

---

## ⭐ Support

If you find this project interesting, consider giving the repository a ⭐ on GitHub!

**Diagnova AI — Your Health, Our Priority.**
