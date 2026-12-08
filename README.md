# عرس بلا زعل | Wedding Management System

> لأنّ الفرحة بتجمعنا... والطاولات بتفرّقنا!

A Flutter application designed to make wedding planning
easier, more organized, and less stressful.

## Live Demo

[Open Wedding App](https://3eresbalaza3al.netlify.app)

## Course Information

- Course: CSCI410 - Mobile Application Development
- Instructor: Ahmad Trad
- Framework: Flutter
- Programming Language: Dart

## Project Overview

عرس بلا زعل helps users organize wedding guests,
manage table reservations, and reduce seating conflicts.

The application provides an interactive Arabic interface
with reusable components, responsive layouts, and
object-oriented programming.

## Implemented Features

### Wedding Setup

- Enter the total number of guests.
- Specify the number of seats per table.
- Automatically calculate the required number of tables.
- Validate user inputs.

### Seating Planner

- Interactive round tables.
- Manual and smart guest seating.
- VIP table management.
- Group-based seating suggestions.
- Automatic selection of the next available table.
- Real-time seating counters and progress.

### Guest Management

- Add guests using first and last names.
- Edit guest information.
- Remove guests.
- Move guests between tables.
- Prevent duplicate reservations.
- Search guests by name or group.
- Navigate directly to a guest's table.
- Undo the latest guest management operation.

### PDF Export

- Export the wedding seating arrangement.
- Display table numbers and guest names.
- Support Arabic and English names.

## Planned Features

- Attendance Management
- Hall Designer
- Wedding Invitations
- Wedding Budget
- Wedding Checklist

## Object-Oriented Programming

The project applies several OOP concepts:

| Concept             | Implementation                             |
| ------------------- | ------------------------------------------ |
| Classes and Objects | Wedding, Guest, WeddingTable               |
| Encapsulation       | Private guest names and wedding properties |
| Inheritance         | MyAppBar, InstantRoute, Flutter widgets    |
| Polymorphism        | Overridden build methods                   |
| Composition         | Wedding contains tables and guests         |
| Constructors        | Object initialization                      |
| Named Constructors  | GuestCard.directory                        |
| Getters             | Guest names, seating counters and progress |
| Generics            | InstantRoute<T>                            |
| Reusability         | Shared UI components                       |

## Project Structure

```text
lib/
├── components/
│   ├── app_bar.dart
│   ├── button.dart
│   ├── category.dart
│   ├── counter_card.dart
│   ├── edit_dialog.dart
│   ├── feature.dart
│   ├── guest_card.dart
│   ├── header.dart
│   ├── input.dart
│   ├── pdf_export.dart
│   ├── rings.dart
│   ├── route.dart
│   └── table_card.dart
├── models/
│   ├── guest.dart
│   ├── wedding.dart
│   └── wedding_table.dart
├── theme/
│   ├── colors.dart
│   └── styles.dart
├── main.dart
├── welcome.dart
├── dashboard.dart
├── setup.dart
├── seating.dart
└── guest_list.dart

test/
├── wedding_test.dart
└── widget_test.dart
```

## Application Architecture

The application separates the user interface from
the main business logic.

- Models manage wedding data and operations.
- Components provide reusable interface elements.
- Pages manage user interactions and navigation.
- Theme files centralize colors and text styles.

## Design

The application uses a wedding-inspired visual identity.

- Dark Navy: #0D202B
- Deep Teal: #123B45
- Gold: #D8B982
- Turquoise: #27B7B2
- Ivory: #F6F0E7

Typography:

- Alexandria
- ElMessiri
- Rakkas

## Automated Testing

The project includes 32 automated tests.

| Test Type    | Passed | Failed |
| ------------ | -----: | -----: |
| Unit Tests   |     23 |      0 |
| Widget Tests |      9 |      0 |
| Total        |     32 |      0 |

Unit tests cover wedding calculations, guest validation,
smart seating, editing, moving, deleting, and undo logic.

Widget tests cover navigation, guest registration,
editing dialogs, searching, and table selection.

## Getting Started

Make sure Flutter SDK is installed.

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run -d chrome
```

Run automated tests:

```bash
flutter test
```

Build a fresh web release before uploading `build/web` to Netlify:

```bash
flutter clean
flutter pub get
flutter build web --release
```

Use a fresh release build after dependency changes. Flutter 3.35.5 can reuse
an older generated web plugin registrant in an incremental build. If that
registrant omits Shared Preferences, startup stops before it can restore the
theme and render Welcome. Upload the complete `build/web` folder from the
same build so the bootstrap, JavaScript, service worker, and assets match.

## Data Management

The application does not use a database.

Wedding information is stored in memory and shared
between screens during the current application session.

Data resets when the application is restarted or
the browser is refreshed.

## Project Status

The seating planner and guest management features
are implemented and tested.

Additional wedding management features are planned
for future development.
