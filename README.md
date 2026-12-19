
# EduTrack – Student Study and Learning Management Application

EduTrack is an Android-based mobile application developed using Flutter and Dart for the CI6330 Mobile Application Development coursework.

The application provides students with a centralised platform to organise their academic activities, manage modules, track assignments, schedule study sessions and maintain personal study notes.

## 1. Main Features

- **User Authentication:** Registration and login using Firebase Authentication.
- **Dashboard:** Displays academic summaries, assignment progress and upcoming activities.
- **Module Management:** Create, view, update and delete academic modules.
- **Assignment Management:** Manage assignment details, deadlines, priorities and completion status.
- **Study Planner:** Create and manage scheduled study sessions.
- **Study Notes:** Create, view, update and delete personal study notes.
- **API Test Lab:** Demonstrates HTTP communication and response handling through a Node.js test server.
- **Offline Support:** Allows supported study note operations using Cloud Firestore local persistence.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Provider | State management |
| Dio | HTTP client |
| Connectivity Plus | Network connectivity monitoring |
| Node.js | Local REST API test server |
| Git and GitHub | Version control and source code hosting |

## 3. Application Architecture

EduTrack follows a layered, feature-based architecture with Provider state management and a Repository approach.

Main project directories:

```text
lib/
 ├── core/
 ├── data/
 │    ├── models/
 │    ├── repositories/
 │    └── services/
 ├── features/
 │    ├── auth/
 │    ├── dashboard/
 │    ├── modules/
 │    ├── assignments/
 │    ├── planner/
 │    ├── notes/
 │    ├── api_lab/
 │    └── home/
 ├── providers/
 ├── widgets/
 └── main.dart

test/
test_server/
android/
```

## 4. Prerequisites

Install the following tools before running the application:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio or Android SDK
- Visual Studio Code (recommended)
- Git
- Node.js

Check the development environment:

```bash
flutter doctor
flutter --version
dart --version
node --version
```

## 5. Getting Started

Clone the repository:

```bash
git clone https://github.com/yashilance25-afk/EduTrack.git
```

Open the project directory:

```bash
cd EduTrack
```

Install Flutter dependencies:

```bash
flutter pub get
```

## 6. Firebase Configuration

EduTrack uses the following Firebase project:

- Firebase Project ID: `edutrack-51fd`
- Android Application ID: `lk.esoft.edutrack`

To configure Firebase:

1. Open the Firebase Console.
2. Select the `edutrack-51fd` project.
3. Enable Email/Password authentication under Authentication sign-in providers.
4. Create or verify the Cloud Firestore database.
5. Ensure that the Android application is registered using the package ID `lk.esoft.edutrack`.
6. Make sure the project has the correct Firebase configuration.

The FlutterFire CLI can be used to generate the Firebase configuration when required:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=edutrack-51fd
```

The command generates or updates `lib/firebase_options.dart`.

For Android native Firebase configuration, download the correct `google-services.json` file from Firebase Project Settings and place it inside:

```text
android/app/google-services.json
```

The Android configuration file is excluded through `.gitignore` and should not be committed to this repository.

The Firestore security rules are maintained in:

```text
firestore.rules
```

To deploy the rules, use the Firebase CLI with the appropriate project access:

```bash
firebase login
firebase deploy --only firestore:rules --project edutrack-51fd
```

## 7. Running the Application

Connect an Android emulator or physical Android device.

Run the application:

```bash
flutter run
```

To build the release APK:

```bash
flutter build apk --release
```

The generated APK is located at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 8. API Test Server Setup

EduTrack includes a separate Node.js-based test server for the API Test Lab.

The server is maintained in:

```text
test_server/server.js
```

Open a terminal in the project directory and run:

```bash
cd test_server
node server.js
```

The server runs on port `3000`.

For the Android emulator, the API base URL is:

```text
http://10.0.2.2:3000
```

For a physical Android device, configure the API base URL in `api_service.dart` using the development computer's local network IP address. Both devices should be connected to the same network, and firewall access to port 3000 may be required.

The API Test Lab demonstrates the following scenarios:

| Endpoint | HTTP Method | Demonstration |
|---|---|---|
| `/health` | GET | HTTP 200 OK |
| `/items` | POST | HTTP 400 Bad Request for invalid input |
| `/fail` | GET | HTTP 500 Internal Server Error |
| `/continue` | POST | HTTP 100 Continue followed by HTTP 200 OK |

The Node.js test server is separate from Firebase and does not manage the application's main academic records.

## 9. Online and Offline Functionality

Cloud Firestore is used to store and synchronise academic records.

The main academic features use the Firestore database through the `CrudRepository` and `CollectionProvider` components.

The Study Notes feature demonstrates offline functionality using Firestore local persistence.

Previously accessed notes can remain available through the local cache. Supported offline changes are queued locally and synchronised with Cloud Firestore when network connectivity is restored.

The `SyncStatusIndicator` provides feedback about connectivity and synchronisation status.

Note: The offline functionality described here is based on the implemented and tested Study Notes workflow.

## 10. Testing and Verification

The following development and testing activities were completed:

- Main academic CRUD operations were tested.
- Offline Study Notes operations were tested.
- Cloud Firestore synchronisation was verified after reconnecting.
- HTTP 200, 400 and 500 response scenarios were tested.
- HTTP 100 Continue followed by HTTP 200 was tested.
- All nine automated Flutter tests passed.
- Flutter static analysis completed without errors, with three informational lint suggestions.
- The release APK was successfully generated and installed on the Android emulator.

## 11. Source Code Repository

GitHub Repository:

https://github.com/yashilance25-afk/EduTrack

## 12. Project Scope

EduTrack was developed as an Android mobile application for the CI6330 Mobile Application Development coursework. Its main objective is to demonstrate practical mobile application development, Firebase backend integration, state management, CRUD operations, selected offline functionality, REST API communication and software testing.
