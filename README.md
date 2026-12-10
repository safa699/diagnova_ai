<div align="center">

# 🩺 Diagnova AI

### Your Health, Our Priority.

**An AI-powered healthcare companion built with Flutter, Firebase, and on-device machine learning.**

<img src="https://img.shields.io/badge/Flutter-Mobile%20App-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
<img src="https://img.shields.io/badge/Firebase-Backend-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
<img src="https://img.shields.io/badge/ML-On--Device%20Models-087E8B?style=for-the-badge" />


<div align="center">

<a href="https://github.com/safa699/Diagnova_ai">
  <img src="https://img.shields.io/badge/PROJECT%20REPOSITORY-102A43?style=for-the-badge&logo=github&logoColor=white" alt="Project Repository"/>
</a>
<a href="https://github.com/safa699">
  <img src="https://img.shields.io/badge/DEVELOPER%20GITHUB-087E8B?style=for-the-badge&logo=github&logoColor=white" alt="Developer GitHub"/>
</a>
<a href="https://www.linkedin.com/in/safa-waseem-b67417421/">
  <img src="https://img.shields.io/badge/LINKEDIN-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn"/>
</a>

</div>
</div>



---

## 🌿 About the Project

**Diagnova AI** is a Flutter-based smart healthcare application designed to bring essential healthcare services into one mobile experience. It combines symptom assessment, an AI health assistant, prescription scanning, medical record management, appointment services, and medicine-related tools.

The project integrates **custom on-device machine-learning models** for symptom assessment and chatbot intent classification, alongside Firebase-powered authentication and cloud data management. Its prescription scanner uses image text recognition to extract prescription content and support medicine information processing.

The aim is to make everyday healthcare interactions more accessible through a responsive, organized, and user-friendly mobile application.

## ✨ Core Features

| Feature | Description |
|---|---|
| 🔐 Authentication | Firebase Email/Password login, Google Sign-In, password reset, and account provider linking. |
| 🏠 Home Dashboard | Quick Access, Explore All Services, Favorites, Health Overview, and Daily Tip. |
| 🩺 Symptom Checker | Select symptoms, review information, run local model assessment, and view results. |
| 🤖 AI Health Assistant | Custom chatbot model, text preprocessing, intent classification, and response mapping. |
| 📷 Prescription Scanner | Capture/select prescription images, extract text with OCR, and process medicine-related information. |
| 📁 Medical Records | Manage patient medical information and records, including blood group, allergies, medications, and conditions. |
| 📅 Appointments | Appointment booking workflow, doctor-related information, and patient-specific appointment records. |
| 💊 Medicine Services | Medicine catalogue and reminder-related functionality. |
| ⭐ Favorites | Save and remove frequently used services with user-specific Firestore storage. |
| 👤 User Profile | User profile and personal information features. |

## 🧠 AI & Machine Learning

Diagnova AI includes custom machine-learning components that run locally for its core symptom and chatbot workflows.

### 1. Symptom Assessment Model

**Model:** `symptom_model.tflite`

Supporting assets:
- `symptom_features.json`
- `symptom_labels.json`

The selected symptoms are prepared as model input features. The local model performs inference, and its output is mapped to an assessment result for display in the application.

```text
Selected Symptoms
       ↓
Feature Preparation
       ↓
symptom_model.tflite
       ↓
Output / Label Mapping
       ↓
Assessment Result
       ↓
Prediction History
```

### 2. AI Health Assistant Model

**Model:** `chatbot_model.tflite`

Supporting assets:
- `chatbot_vocab.json`
- `chatbot_labels.json`
- `chatbot_responses.json`

The chatbot processes the user's message, prepares vocabulary-based input, predicts an intent using the local model, and maps the predicted label to a configured response.

```text
User Message
     ↓
Text Preprocessing
     ↓
Vocabulary Processing
     ↓
chatbot_model.tflite
     ↓
Intent Classification
     ↓
Response Mapping
     ↓
AI Assistant Reply
```

### 3. Prescription Scanner & OCR

The prescription scanner follows an image-to-text workflow. It uses **Google ML Kit Text Recognition (OCR)** to extract text from prescription images. The recognized text can then be processed for medicine-related information and catalogue matching.

```text
Prescription Image
        ↓
Camera / Gallery
        ↓
Google ML Kit Text Recognition
        ↓
Extracted Prescription Text
        ↓
Text Processing & Medicine Matching
        ↓
Review / Save Workflow
```

> **Technical clarification:** OCR text recognition is not the same as a separately trained prescription-classification model. The scanner implementation described here uses image text recognition and medicine information processing. The two explicitly identified `.tflite` assets in this project context are the symptom assessment and chatbot models.

## 🧰 Technology Stack

| Category | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| Authentication | Firebase Authentication, Google Sign-In |
| Cloud database | Cloud Firestore |
| File/backend integrations | Firebase Storage, configured Supabase services |
| On-device machine learning | TensorFlow Lite / LiteRT |
| Prescription text recognition | Google ML Kit |
| Image handling | Image Picker |
| Development tools | Android Studio, Visual Studio Code |
| Version control | Git, GitHub |

## 🏗️ Application Architecture

The project uses a feature-oriented Flutter structure with separate screens, reusable widgets, constants, data, and supporting services.

- **Presentation layer:** Flutter screens and reusable UI components.
- **Authentication layer:** Firebase Authentication and Google Sign-In.
- **Cloud data layer:** Cloud Firestore for user-related application data.
- **Machine-learning layer:** Local model inference for symptom assessment and chatbot intent classification.
- **Prescription processing:** Image selection, OCR text recognition, and medicine information processing.
- **Backend integrations:** Firebase and configured Supabase functionality.

## 🔥 Firebase Data Organization

Firebase Authentication identifies users, while Cloud Firestore stores application data.

| Firestore path / collection | Purpose |
|---|---|
| `users` | User profile and related information |
| `appointments` | Appointment records |
| `medical_records` | Patient medical records |
| `users/{uid}/prediction_history` | Symptom assessment history |
| `users/{uid}/favorites` | Saved favorite services |

Firestore Security Rules should restrict access to each user's own private data.

## 📱 Application Screenshots

Explore the main screens of **Diagnova AI** below.

<div align="center">

<table>
  <tr>
    <td align="center">
      <strong>Splash Screen</strong><br/>
      <img src="screenshots/splash.png" width="190" alt="Splash Screen"/>
    </td>
    <td align="center">
      <strong>Login</strong><br/>
      <img src="screenshots/login.png" width="190" alt="Login Screen"/>
    </td>
    <td align="center">
      <strong>Create Account</strong><br/>
      <img src="screenshots/create_account.png" width="190" alt="Create Account Screen"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>Home Dashboard</strong><br/>
      <img src="screenshots/home.png" width="190" alt="Home Dashboard"/>
    </td>
    <td align="center">
      <strong>AI Assistant</strong><br/>
      <img src="screenshots/ai_assistant.png" width="190" alt="AI Assistant"/>
    </td>
    <td align="center">
      <strong>Doctors</strong><br/>
      <img src="screenshots/doctors.png" width="190" alt="Doctors Screen"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>My Appointments</strong><br/>
      <img src="screenshots/my_appointments.png" width="190" alt="My Appointments"/>
    </td>
    <td align="center">
      <strong>Medical Records</strong><br/>
      <img src="screenshots/medical_record.png" width="190" alt="Medical Records"/>
    </td>
    <td align="center">
      <strong>Prescription Scanner</strong><br/>
      <img src="screenshots/scan_prescription.png" width="190" alt="Prescription Scanner"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>Medicine Store</strong><br/>
      <img src="screenshots/medicine_store.png" width="190" alt="Medicine Store"/>
    </td>
    <td align="center">
      <strong>Medicine Reminder</strong><br/>
      <img src="screenshots/medicine_reminder.png" width="190" alt="Medicine Reminder"/>
    </td>
    <td align="center">
      <strong>Profile</strong><br/>
      <img src="screenshots/profile.png" width="190" alt="Profile Screen"/>
    </td>
  </tr>
</table>

</div>

> **Note:** Keep the `screenshots` folder in the repository root and preserve these exact image filenames so the screenshots render correctly on GitHub.

## 📂 Project Structure

High-level project organization (individual filenames and asset locations may vary):

```text
Diagnova_ai/
│
├── android/
├── ios/
├── web/
├── assets/
│   └── models/
│       ├── symptom_model.tflite
│       ├── symptom_features.json
│       ├── symptom_labels.json
│       ├── chatbot_model.tflite
│       ├── chatbot_vocab.json
│       ├── chatbot_labels.json
│       └── chatbot_responses.json
│
├── lib/
│   ├── constants/
│   ├── data/
│   ├── screens/
│   │   ├── auth/
│   │   ├── home/
│   │   ├── appointments/
│   │   ├── medical/
│   │   └── ...
│   ├── services/
│   ├── widgets/
│   ├── firebase_options.dart
│   └── main.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK compatible with `pubspec.yaml`
- Android Studio or Visual Studio Code
- Android emulator or physical Android device
- Git
- Firebase project for cloud features

### 1. Clone the repository

```bash
git clone https://github.com/safa699/Diagnova_ai.git
```

### 2. Open the project

```bash
cd Diagnova_ai
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

1. Create or select a Firebase project.
2. Register the Android application using the package name configured in the project.
3. Add the appropriate Firebase Android configuration file.
4. Enable Email/Password and Google authentication providers if using both.
5. Create/configure Cloud Firestore.
6. Configure SHA-1 and SHA-256 fingerprints for Google Sign-In.
7. Apply secure Firestore Security Rules.

### 5. Check the project

```bash
flutter analyze
```

### 6. Run the application

```bash
flutter run
```

## ⚙️ Configuration & Security

Before running the project with your own backend:

- Verify Firebase initialization and Android configuration.
- Enable the required Firebase Authentication providers.
- Configure Firestore collections and security rules.
- Configure Supabase settings if using features that depend on Supabase.
- Ensure model and JSON assets are declared in the Flutter asset configuration.
- Do not publish private keys, service-account files, passwords, signing credentials, or secret environment files in a public repository.

## 📦 Build Android APK

```bash
flutter clean
flutter pub get
flutter build apk --release
```

The APK is normally generated at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 🛣️ Future Enhancements

- Expand symptom coverage and evaluate model performance with additional data.
- Improve chatbot intent coverage and handling of unknown questions.
- Enhance prescription text extraction and medicine matching.
- Expand doctor discovery and appointment workflows.
- Improve medical record organization and upload experience.
- Add more testing, accessibility, and performance improvements.
- Enhance health activity summaries and reporting.

## ⚠️ Medical Disclaimer

Diagnova AI is an educational software project and is not a substitute for professional medical advice, diagnosis, or treatment.

Symptom assessment and chatbot responses are informational and may be incomplete or inaccurate. Do not use this application to make emergency medical decisions. Always consult a qualified healthcare professional for medical concerns.

## 👩‍💻 Developer

<div align="center">

### Safa Waseem

**BS Computer Science | Flutter & AI/ML Enthusiast**

[![GitHub](https://img.shields.io/badge/GitHub-safa699-181717?style=for-the-badge&logo=github)](https://github.com/safa699)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Safa%20Waseem-0A66C2?style=for-the-badge&logo=linkedin)](https://www.linkedin.com/in/safa-waseem-b67417421/)

</div>

---

<div align="center">

**Diagnova AI — Your Health, Our Priority.**

⭐ If you find this project interesting, consider starring the repository!

</div>
