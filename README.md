# Tour Explorer - Flutter Firebase Demo

Tour Explorer is a mobile-first Flutter demo app built as a portfolio MVP for an interactive tour discovery experience.

The app allows users to browse city tours, search available experiences, register/login with Firebase Authentication, save favorite tours and track their recent activity using Cloud Firestore.

## Project Goal

The goal of this project is to demonstrate the ability to build a small but realistic Flutter/Firebase application with:

* user authentication
* user-based data persistence
* dynamic navigation
* Firestore integration
* search functionality
* favorites management
* recent activity tracking
* clean mobile UI structure

This project is intended as a recruitment/portfolio demo.

## Features

### Authentication

* User registration with Firebase Authentication
* User login
* User logout
* Guest mode for unauthenticated users

### Tour Experience

* Tour list with images
* Dynamic tour detail pages
* Dynamic step detail pages
* Asset-based tour and step images
* Search functionality for tours

### User Activity

* Last activity card
* Firestore-based user tracking
* Recent activity history
* Favorite tours saved per user

### Firebase Integration

* Firebase Core
* Firebase Authentication
* Cloud Firestore
* User-specific Firestore documents

## Tech Stack

* Flutter
* Dart
* Firebase Core
* Firebase Authentication
* Cloud Firestore
* Material 3 UI

## Main Screens

* Home page with hero section
* Tour search
* Featured tours
* Tour detail page
* Step detail page
* Login page
* Register page
* Last activity page
* Favorites and recent activity section

## Firestore Data Structure

The app stores user data inside the `utenti` collection.

Example document:

```json
{
  "email": "user@email.com",
  "tourId": 2,
  "stepId": 1,
  "label": "Tour 2 - Tappa 1",
  "favoriteTours": [1, 3],
  "history": [
    {
      "tourId": 2,
      "stepId": 1,
      "label": "Tour 2 - Tappa 1",
      "createdAt": "2026-06-17T10:00:00.000"
    }
  ],
  "updatedAt": "serverTimestamp"
}
```

## How to Run the Project

1. Clone the repository:

```bash
git clone https://github.com/MarioDiBiase1/tour-explorer-flutter-firebase.git
```

2. Open the project folder:

```bash
cd tour-explorer-flutter-firebase
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the app:

```bash
flutter run
```

## Firebase Setup

This project uses Firebase Authentication and Cloud Firestore.

To run the app correctly, Firebase must be configured for the Flutter project.

Required Firebase services:

* Authentication with email/password provider enabled
* Cloud Firestore database enabled
* Firebase configuration files included in the project

## Notes

This is a demo MVP created to showcase Flutter/Firebase development skills.

The app is intentionally structured as a portfolio project and can be expanded with:

* Google Sign-In
* admin dashboard
* real tour data from Firestore
* map integration
* booking system
* payment flow
* push notifications

## Author

Mario Di Biase
