<div align="center">

# 🩺 Diagnova AI.

### Your Health, Our Priority.

**An AI-powered healthcare companion built with Flutter, Firebase, and on-device machine learning.**

<img src="https://img.shields.io/badge/Flutter-Mobile%20App-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
<img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
<img src="https://img.shields.io/badge/Firebase-Backend-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase"/>
<img src="https://img.shields.io/badge/AI-On--Device%20ML-087E8B?style=for-the-badge" alt="On-device ML"/>

<br/>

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

---

## 🌿 About Diagnova AI

**Diagnova AI** is a smart healthcare mobile application developed with **Flutter and Dart**. It brings useful healthcare features together in one place, including symptom assessment, an AI health assistant, prescription scanning, medical records, doctor discovery, appointments, and medicine-related services.

The application combines **on-device machine learning** with **Firebase services** to support AI-assisted health workflows and user-specific data management. The goal is to provide a clean, accessible, and organized digital healthcare experience.

## ✨ Key Features

| Feature | Description |
|---|---|
| 🔐 **Authentication** | User registration and login with Firebase Authentication, including supported Google Sign-In functionality. |
| 🏠 **Home Dashboard** | Central dashboard with Quick Access, Explore All Services, Favorites, Health Overview, and Daily Tip. |
| 🩺 **Symptom Checker** | Select symptoms, review the entered information, run an on-device model assessment, and view the result. |
| 🤖 **AI Health Assistant** | A custom chatbot workflow using text preprocessing, local model-based intent classification, and response mapping. |
| 📷 **Prescription Scanner** | Scan or select a prescription image, recognize its text, and process medicine-related information. |
| 👨‍⚕️ **Doctor Services** | Browse doctor information and access doctor-related appointment workflows. |
| 📅 **Appointments** | Book and view patient-specific appointment records. |
| 📁 **Medical Records** | Manage medical information and records, including blood group, allergies, medications, and medical conditions. |
| 💊 **Medicine Store** | Browse the medicine catalogue and view medicine details. |
| ⏰ **Medicine Reminder** | Access medicine reminder functionality. |
| ⭐ **Favorites** | Save frequently used services for quick access from the home dashboard. |
| 👤 **Profile** | View and manage user profile information. |

## 🧠 AI & Machine Learning

Diagnova AI uses local machine-learning workflows for its symptom assessment and chatbot features. The prescription scanner combines OCR-based text extraction with medicine-information processing and its trained model-assisted workflow.

### 1. Symptom Assessment

**Model asset:** `symptom_model.tflite`

Supporting files:

- `symptom_features.json`
- `symptom_labels.json`

The selected symptoms are converted into model input features. The on-device model performs inference, and its output is mapped to an assessment result that can be presented in the application.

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

### 2. AI Health Assistant

**Model asset:** `chatbot_model.tflite`

Supporting files:

- `chatbot_vocab.json`
- `chatbot_labels.json`
- `chatbot_responses.json`

The chatbot processes a user's message, prepares vocabulary-based input, predicts an intent using the local model, and maps the predicted label to a configured response.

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

### 3. Prescription Scanner

The prescription-scanning workflow accepts an image from the camera or gallery, extracts text through OCR, and processes the recognized prescription information for medicine-related matching and review. The project also includes a trained model-assisted prescription-processing component.

```text
Prescription Image
       ↓
Camera / Gallery
       ↓
Text Recognition (OCR)
       ↓
Extracted Prescription Text
       ↓
Trained Processing / Medicine Matching
       ↓
Review and Save
```

> **Implementation note:** The README describes the scanner workflow without guessing a model filename or training dataset. Add the exact scanner model asset name and training details here if you want them documented explicitly.

## 🧰 Technology Stack

| Category | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| Authentication | Firebase Authentication, Google Sign-In |
| Cloud database | Cloud Firestore |
| Backend / file integrations | Firebase services, configured Supabase services |
| On-device machine learning | TensorFlow Lite / LiteRT |
| Prescription text recognition | Google ML Kit Text Recognition (OCR) |
| Image handling | Image Picker |
| Development tools | Android Studio, Visual Studio Code |
| Version control | Git, GitHub |

## 🏗️ Application Architecture

The application follows a feature-oriented Flutter structure with separate screens, reusable widgets, constants, data files, and supporting services.

- **Presentation layer:** Flutter screens and reusable UI components.
- **Authentication layer:** Firebase Authentication and supported sign-in providers.
- **Cloud data layer:** Cloud Firestore for user-related application data.
- **Machine-learning layer:** Local inference for symptom assessment and chatbot intent classification.
- **Prescription processing:** Image selection, OCR text recognition, trained processing workflow, and medicine information matching.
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

**Security:** Firestore Security Rules should ensure that authenticated users can access only the data they are authorized to read or modify.

## 📱 Application Screenshots

The following screenshots are stored in the repository's `screenshots/` folder. The image filenames below match the folder filenames.

<div align="center">

<table>
  <tr>
    <td align="center" width="33%">
      <strong>Splash Screen</strong><br/><br/>
      <img src="Screenshots/splash.png" width="190" alt="Diagnova AI Splash Screen"/>
    </td>
    <td align="center" width="33%">
      <strong>Login</strong><br/><br/>
      <img src="Screenshots/login.png" width="190" alt="Login Screen"/>
    </td>
    <td align="center" width="33%">
      <strong>Create Account</strong><br/><br/>
      <img src="Screenshots/create_account.png" width="190" alt="Create Account Screen"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>Home Dashboard</strong><br/><br/>
      <img src="Screenshots/home.png" width="190" alt="Home Dashboard"/>
    </td>
    <td align="center">
      <strong>AI Assistant</strong><br/><br/>
      <img src="Screenshots/ai_assistant.png" width="190" alt="AI Assistant"/>
    </td>
    <td align="center">
      <strong>Doctors</strong><br/><br/>
      <img src="Screenshots/doctors.png" width="190" alt="Doctors Screen"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>My Appointments</strong><br/><br/>
      <img src="Screenshots/my_appointments.png" width="190" alt="My Appointments"/>
    </td>
    <td align="center">
      <strong>Medical Record</strong><br/><br/>
      <img src="Screenshots/medical_record.png" width="190" alt="Medical Record"/>
    </td>
    <td align="center">
      <strong>Prescription Scanner</strong><br/><br/>
      <img src="Screenshots/scan_prescription.png" width="190" alt="Prescription Scanner"/>
    </td>
  </tr>
  <tr>
    <td align="center">
      <strong>Medicine Store</strong><br/><br/>
      <img src="Screenshots/medicine_store.png" width="190" alt="Medicine Store"/>
    </td>
    <td align="center">
      <strong>Medicine Reminder</strong><br/><br/>
      <img src="Screenshots/medicine_reminder.png" width="190" alt="Medicine Reminder"/>
    </td>
    <td align="center">
      <strong>Profile</strong><br/><br/>
      <img src="Screenshots/profile.png" width="190" alt="Profile Screen"/>
    </td>
  </tr>
</table>

</div>

## 📂 Project Structure

The following is a high-level view of the Flutter project organization. Actual folders and asset locations may vary in the repository.

```text
Diagnova_ai/
├── android/
├── ios/
├── macos/
├── web/
├── assets/
│   └── models/
├── diagnova_ml/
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
├── screenshots/
│   ├── ai_assistant.png
│   ├── create_account.png
│   ├── doctors.png
│   ├── home.png
│   ├── login.png
│   ├── medical_record.png
│   ├── medicine_reminder.png
│   ├── medicine_store.png
│   ├── my_appointments.png
│   ├── profile.png
│   ├── scan_prescription.png
│   └── splash.png
├── test/
├── pubspec.yaml
└── README.md
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK compatible with the project's `pubspec.yaml`
- Android Studio or Visual Studio Code
- Android emulator or physical Android device
- Git
- A Firebase project for cloud features

### 1. Clone the repository

```bash
git clone https://github.com/safa699/Diagnova_ai.git
```

### 2. Open the project folder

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
3. Add the required Firebase Android configuration file.
4. Enable the authentication providers used by the application.
5. Configure Cloud Firestore.
6. Configure SHA-1 and SHA-256 fingerprints if Google Sign-In is enabled.
7. Apply secure Firestore Security Rules.

### 5. Analyze the project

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
- Configure Supabase settings if a feature depends on Supabase.
- Ensure model and JSON assets are declared in Flutter's asset configuration.
- Never publish private keys, service-account files, passwords, signing credentials, or secret environment files in a public repository.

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

Diagnova AI is an educational software project and is **not a substitute for professional medical advice, diagnosis, or treatment**.

Symptom assessment and chatbot responses are informational and may be incomplete or inaccurate. Do not use this application to make emergency medical decisions. Always consult a qualified healthcare professional for medical concerns.

## 👩‍💻 Developer

<div align="center">

### Safa Waseem

**BS Computer Science | Flutter & AI/ML Enthusiast**

<a href="https://github.com/safa699">
  <img src="https://img.shields.io/badge/GitHub-safa699-181717?style=for-the-badge&logo=github" alt="GitHub"/>
</a>
<a href="https://www.linkedin.com/in/safa-waseem-b67417421/">
  <img src="https://img.shields.io/badge/LinkedIn-Safa%20Waseem-0A66C2?style=for-the-badge&logo=linkedin" alt="LinkedIn"/>
</a>

</div>

---

<div align="center">

**Diagnova AI — Your Health, Our Priority.**

⭐ If you find this project interesting, consider starring the repository!

</div>
