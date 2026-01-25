[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/Q7PXoO5J)

IIITStudent

# HackIIIT - Student Digital Pass System

**HackIIIT** is a comprehensive student mobility management app designed to streamline the process of exiting/entering the campus and managing visitor requests. It replaces traditional paper logs with a secure, real-time digital solution.

### 🌟 USP (Unique Selling Propositions)
*   **Touchless Experience**: Generate QR codes for both Out-Passes and Visitor entries, scanned instantly by security guards.
*   **Real-Time Tracking**: Visual timeline tracking (Hostel Out -> Campus Out -> Campus In -> Hostel In) keeps students informed of their status.
*   **Security & Accountability**: Enforces "One Active Pass" rule and mandatory gadget declarations (Laptops/Cameras) with serial numbers to prevent theft.
*   **Visitor Management**: Simplified visitor invites with tracking for visitor count and validity, plus the ability to cancel requests before entry.

### 🚀 Key Features

#### 1. Digital Out-Pass
*   **Seamless Application**: Apply for a leave/out-pass in seconds.
*   **Gadget Declaration**: Declare expensive gadgets (Laptop count, Serial No.) during application for verified exit/entry.
*   **Dynamic Timeline**: A 4-step interactive timeline visualizes your journey:
    1.  Departed Hostel
    2.  Left Campus (Main Gate)
    3.  Returned to Campus
    4.  Returned to Hostel
*   **Blocking Mechanism**: Prevents creating multiple concurrent out-passes to ensure data integrity.

#### 2. Visitor Management
*   **Instant Invitations**: Create visitor passes with visitor name, phone number, and count (e.g., "3 Visitors").
*   **Active Dashboard**: Dedicated dashboard showing only *active* visitor passes for quick access.
*   **Cancellation**: Ability to cancel a visitor pass request *before* the visitor arrives.

#### 3. Ticket History & Filters
*   **Comprehensive Log**: View detailed history of all past movements (Leaves and Visitors).
*   **Smart Filtering**: Separate tabs for Leave/Visitor history with filters for **All**, **Active**, and **Completed** passes.

#### 4. Profile Management
*   **Personal Details**: Manages student identity including Roll No, Mobile, **Hostel Name**, and **Room Number**.
*   **Device Registry**: One-time setup of laptop details for quicker pass generation.

### 🛠️ Tech Stack
*   **Frontend**: Flutter (Dart)
*   **Backend**: Firebase (Firestore, Auth)
*   **Authentication**: Email/Password

---

# HackIIIT Guard - Smart Campus Security System

The **HackIIIT Guard App** is a dedicated mobile interface designed for campus security personnel to streamline the verification of students and visitors. It replaces manual register entries with a fast, secure, and digital QR-based workflow.

### 🌟 USP (Unique Selling Propositions)
-   **Zero-Fraud Design**: Fetches data in real-time from the server. Screenshots of old QR codes will be flagged as "Used" or "Invalid" instantly.
-   **"Glanceable" UI**: Designed specifically for non-tech-savvy users. Big buttons, color-coded statuses (Green for Go, Red for Stop), and large fonts reduce eye strain and training time.
-   **Integrated Workflow**: A single app handles the entire lifecycle:
    -   Student Exit -> Student Return.
    -   Visitor Entry -> Visitor Exit.
    -   Gadget Declaration -> Verification.

### 🛡️ Key Features for Security Guards

#### 1. Context-Aware QR Scanning
-   **Separate Modes**: Dedicated buttons for "Hostel Mode", "Main Gate Mode", and "Scan Visitor Pass" ensure the guard checks the right database (Students vs Visitors) without confusion.
-   **Auto-Resume**: The camera automatically pauses for verification and restarts instantly after action, enabling rapid processing of cues.

#### 2. Full-Screen Identity Verification
-   **Maximized Visibility**: When a pass is scanned, the app opens a **Full-Screen Page** (not a small popup).
-   **Large Photo Display**: Shows the student's ID photo in a large, centered view (Radius 120), making it effortless to cross-check faces even from a distance.
-   **Bold Logistics**: Student Name and Roll Number are displayed in large, bold text for immediate recognition.

#### 3. Anti-Theft Electronics Check
-   **Dynamic Gadget List**: Automatically fetches and displays *only* the specific electronics (Laptops, Cameras, etc.) declared in the pass.
-   **No Noise**: If no gadgets are declared, the section stays clean ("No extra gadgets declared"), preventing false alarms or confusion about default laptops.

#### 4. Visitor Logic & Host Linking
-   **Host Verification**: When a visitor is scanned, the app displays the **Invited By (Student Name & Roll No)** details. This prevents unauthorized entries by holding students accountable for their guests.
-   **Visitor Count**: Clearly displays how many people are allowed in that specific pass.

