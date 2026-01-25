# HackIIIT Guard - Smart Campus Security System

The **HackIIIT Guard App** is a dedicated mobile interface designed for campus security personnel to streamline the verification of students and visitors. It replaces manual register entries with a fast, secure, and digital QR-based workflow.

## 🚀 Current Implementation Overview
This application connects directly to the campus Firebase Realtime Database to perform instant validation of digital passes. It supports three distinct operational contexts:
1.  **Hostel Gate:** Verifies students leaving/entering the hostel with gadget declarations.
2.  **Main Gate (Student):** Tracks students leaving/entering the campus premises.
3.  **Main Gate (Visitor):** Manages guest entry/exit linked to specific host students.

## 🛡️ Key Features for Security Guards

### 1. **Context-Aware QR Scanning**
-   **Separate Modes:** Dedicated buttons for "Hostel Mode", "Main Gate Mode", and "Scan Visitor Pass" ensure the guard checks the right database (Students vs Visitors) without confusion.
-   **Auto-Resume:** The camera automatically pauses for verification and restarts instantly after action, enabling rapid processing of cues.

### 2. **Full-Screen Identity Verification**
-   **Maximized Visibility:** When a pass is scanned, the app opens a **Full-Screen Page** (not a small popup).
-   **Large Photo Display:** Shows the student's ID photo in a large, centered view (Radius 120), making it effortless to cross-check faces even from a distance.
-   **Bold Logistics:** Student Name and Roll Number are displayed in large, bold text for immediate recognition.

### 3. **Anti-Theft Electronics Check**
-   **Dynamic Gadget List:** Automatically fetches and displays *only* the specific electronics (Laptops, Cameras, etc.) declared in the pass.
-   **No Noise:** If no gadgets are declared, the section stays clean ("No extra gadgets declared"), preventing false alarms or confusion about default laptops.

### 4. **Visitor Logic & Host Linking**
-   **Host Verification:** When a visitor is scanned, the app displays the **Invited By (Student Name & Roll No)** details. This prevents unauthorized entries by holding students accountable for their guests.
-   **Visitor Count:** Clearly displays how many people are allowed in that specific pass.

## 🌟 Unique Selling Propositions (USP)

-   **Zero-Fraud Design:** Fetches data in real-time from the server. Screenshots of old QR codes will be flagged as "Used" or "Invalid" instantly.
-   **"Glanceable" UI:** Designed specifically for non-tech-savvy users. Big buttons, color-coded statuses (Green for Go, Red for Stop), and large fonts reduce eye strain and training time.
-   **Integrated Workflow:** A single app handles the entire lifecycle:
    -   Student Exit -> Student Return.
    -   Visitor Entry -> Visitor Exit.
    -   Gadget Declaration -> Verification.

## 🛠️ How to Run
```bash
flutter run
```
