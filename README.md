[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/Q7PXoO5J)

# HackIIIT - Unified Campus Mobility System (Gate Flow)

<!-- **HackIIIT** is a comprehensive, digital solution designed to modernize campus security and student mobility. It replaces archaic paper logs with a seamless, real-time app ecosystem connecting Students, Guards, and Administrators. -->

<!-- --- -->

## 🧐 The Problem
Traditional campus entry/exit systems rely on **physical registers**:
*   **Inefficient & Slow**: Long queues at gates during peak hours.
*   **Insecure**: No way to verify if a signature is authentic.
*   **No Accountability**: Difficult to track who is currently outside or if a visitor overstayed.
*   **Data Loss**: Paper records are easily damaged or lost, making analytics impossible.

## 💡 The Solution
We implemented a **3-App Ecosystem** powered by a real-time cloud database:
1.  **Student App**: Generates verifiable digital passes (QR Codes).
2.  **Guard App**: instantly scans and validates passes, flagging fraud.
3.  **Admin Dashboard**: Provides high-level oversight and user management.

---

## 🛠️ Tech Stack
*   **Frontend Framework**: [Flutter](https://flutter.dev/) (Dart)
    *   *Why?* Single codebase for Android, iOS, and Web.
*   **Backend & Database**: [Firebase](https://firebase.google.com/)
    *   **Authentication**: Secure Email/Password login.
    *   **Firestore**: scalable NoSQL DB for users and pass logs.
    *   **Realtime Database**: Instant sync for QR status updates.
*   **State Management**: Provider

---

## 🚀 Key Features

### 📱 1. Student App (`Gate Flow`)
*   **Digital Out-Pass**: Apply for leave in seconds.
*   **Live Timeline**: Track your status in real-time (Hostel Out -> Campus Out -> Campus In -> Hostel In).
*   **Gadget Declaration**: Anti-theft feature to declare expensive items (Laptops, Cameras) with serial numbers.
*   **Visitor Management**: Invite guests and cancel requests before they arrive.
*   **Smart Dashboard**: View active passes and ticket history separately.

### 🛡️ 2. Guard App (`GF Guard`)
*   **Context-Aware Scanning**: Separate modes for "Hostel Gate" and "Main Gate".
*   **Zero-Fraud Validation**: Instantly detects reuse of old screenshots or expired passes.
*   **Full-Screen Verification**: displays the student's **Photo, Name, and Roll No** prominently to prevent impersonation.
*   **Visitor Logic**: Shows "Invited By [Student Name]" to ensure accountability.

### 💻 3. Admin Dashboard (`GF Admin`)
*   **Overview Stats**: View total active movements on campus.
*   **User Management**: Manage student and guard credentials.
*   **Analytics**: Visual insights into gate traffic.
---

## 🏃 Instructions to Run

### Prerequisites
*   Flutter SDK installed (`flutter doctor`)
*   Firebase project configured (google-services.json / firebase_options.dart)

### Running the Apps from the source

#### Student App
```bash
cd HackIIIT
flutter pub get
flutter run
```

#### Guard App
```bash
cd HackIIIT_Guard
flutter pub get
flutter run
```

#### Admin Dashboard (Web/Desktop)
```bash
cd HackIIIT_Admin
flutter pub get
flutter run -d chrome
```
---

### Application APKs:
* The three apps( apks) can be downloaded from the below google drive link:
* [Drive Link](https://drive.google.com/drive/folders/1g79Xqfr-eTCA5YHDDZUlvR1IV7wZXB8L?usp=sharing)


---

## 📚 References & Disclosure

### Base Project
This project was developed as part of a university hackathon/assignment to digitize campus logistics.

### 🤖 AI Disclosure
This project utilized **Google Gemini Agent** to assist with:
*   **Code Generation**: Rapid prototyping of UI screens (Student Dashboard, History Tabs).
*   **Refactoring**: Optimizing specific widgets and extracting components.
*   **Documentation**: Generating structure for this README.
*   **Debugging**: Solving state management issues in the multi-step form logic.
*(All AI-generated code was reviewed, tested, and integrated by the human developer.:)*
