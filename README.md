# عرس بلا زعل | Wedding Seating Planner

> لأنّ الفرحة بتجمعنا... والطاولات بتفرّقنا!

A Flutter application designed to simplify wedding guest seating
and table arrangements in an interactive and user-friendly way.

## Live Demo

[Open Wedding Seating Planner](https://3eresbalaza3al.netlify.app)

## About the Project

This application helps wedding organizers calculate the required
number of tables, assign guests to seats, and manage seating
arrangements easily.

The project was developed for the CSCI410 Mobile Application course.

## Features

- Animated welcome screen
- Automatic table calculation
- Interactive round tables and chairs
- Dynamic chair occupancy colors
- Guest name validation
- Duplicate guest prevention
- Move and remove guests
- Automatic switching between available tables
- Live guest counters
- Animated progress bar
- Responsive desktop and mobile layout
- Arabic and English PDF export
- Optimized table rendering for large weddings

## Application Screens

### 1. Welcome Page

An animated introduction featuring wedding rings, custom Arabic
typography, and a transition to the setup page.

### 2. Setup Page

The user enters the total number of guests and the number of
seats per table. The required number of tables is calculated
automatically.

### 3. Seating Page

The user can interact with tables, assign guests, manage seats,
track seating progress, and export the final arrangement as a PDF.

## Technologies Used

- Flutter
- Dart
- Material Design
- Git and GitHub
- Netlify

## Packages

- pdf
- printing
- image

## Project Structure

```text
lib/
├── main.dart
├── welcome.dart
├── setup.dart
├── seating.dart
└── components/
    ├── rings.dart
    ├── entrance.dart
    ├── table_card.dart
    └── pdf_export.dart
```

## Running the Project

Clone the repository:

```bash
git clone https://github.com/rawanjamal1/3eresBalaZa3alV2.git
```

Navigate to the project directory:

```bash
cd 3eresBalaZa3alV2
```

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

## Build for Web

```bash
flutter build web --release
```

## Data Management

The application does not use a database or backend server.
Guest information is managed locally in memory during the
current session.

Users can export their seating arrangements as a PDF before
closing or refreshing the application.

## Academic Information

- University: Lebanese International University (LIU)
- Course: CSCI410 - Mobile Application
- Project: Project 1
- Academic Year: 2026–2027
- Developer: Rawan Jamal

---

Made with Flutter and a little wedding drama.
