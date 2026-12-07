# Farhan Foods — Complete Setup & Deployment Guide

This guide walks through configuring Google Sheets, Google Apps Script, Firebase Authentication, Firebase Cloud Messaging (FCM), the first Admin account, and building the Android APK.

---

## 1. Google Sheets & Google Apps Script Setup

1. Create a new **private** Google Sheet named `Farhan Foods Database`. Keep sharing set to **Restricted** (never make the sheet public).
2. Copy the **Spreadsheet ID** from the URL (`https://docs.google.com/spreadsheets/d/<SPREADSHEET_ID>/edit`).
3. Open **Extensions → Apps Script** inside the Google Sheet (or create a standalone Apps Script project).
4. Copy the contents of `google_apps_script/Code.gs` and `google_apps_script/appsscript.json` into the Apps Script project.
5. Open **Project Settings → Script Properties** and add:
   - `SPREADSHEET_ID`: `<your Google Sheet ID>`
   - `FIREBASE_WEB_API_KEY`: `<your Firebase Project Web API Key>` (found in Firebase Console → Project Settings → General)
   - `DRIVE_IMAGES_FOLDER_ID`: *(optional)* Google Drive folder ID for uploaded product images
   - `FCM_SERVER_KEY`: *(optional)* for push notifications to admin devices
6. In the Apps Script editor, select **`seedInitialData`** from the function dropdown and click **Run**. Grant permissions when prompted.
   - This creates all 8 tabs (`Products`, `Customers`, `Orders`, `OrderItems`, `Notifications`, `Categories`, `Settings`, `Admins`), seeds the 6 food categories, seeds all 11 menu items (7 with initial prices + `Achaar`, `Raita`, `Salad`, `Shami` ready for admin pricing), and initializes default `Settings`.
7. Click **Deploy → New deployment → Web app**:
   - **Execute as**: `Me`
   - **Who has access**: `Anyone`
   - Copy the deployed Web App URL ending in `/exec`.

---

## 2. Firebase Authentication Setup

1. Go to the [Firebase Console](https://console.firebase.google.com/) and create a project (e.g., `farhan-foods`).
2. Enable **Authentication → Sign-in method → Email/Password**.
3. Register an Android app with package name **`com.farhanfoods.app`**.
4. Download `google-services.json` and place it at:
   `android/app/google-services.json`
5. In `android/app/build.gradle`, uncomment:
   ```gradle
   id "com.google.gms.google-services"
   ```
6. Run FlutterFire CLI from the project root to generate real platform options in `lib/firebase_options.dart`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --project=<your-firebase-project-id>
   ```

---

## 3. First Admin Account Setup (Secure Role Assignment)

Users can **never** register themselves as admin from the Flutter app.

1. Register or create the restaurant owner's account in **Firebase Console → Authentication → Users** (or sign up normally in the app once).
2. Copy the owner's **User UID** from Firebase Console.
3. Open your private Google Sheet → **`Admins`** tab and add a row:
   - `AdminUID`: `<Firebase User UID>`
   - `Email`: `<Owner Email>`
   - `Name`: `Farhan Foods Owner`
   - `FcmToken`: *(auto-filled on admin login)*
   - `IsActive`: `TRUE`
   - `CreatedAt`: `<ISO date>`
4. Sign in with that account in the Flutter app. The backend verifies the Firebase ID token, matches `AdminUID` in the `Admins` sheet, and routes the user directly to the Admin Dashboard.

---

## 4. Firebase Cloud Messaging (Admin Push Notifications)

1. In Firebase Console, ensure **Cloud Messaging** is enabled for your project.
2. When an admin signs in on Android, the app requests notification permission (`POST_NOTIFICATIONS` on Android 13+), subscribes to the `farhan_admin_orders` topic, and stores the admin's FCM token in the `Admins` sheet.
3. Lock-screen payloads only include `Order ID` and `Total` (no customer phone number or street address).
4. Configure `FCM_SERVER_KEY` (or migrate `sendAdminPushNotification_` in `Code.gs` to FCM HTTP v1 OAuth2) in Script Properties.

---

## 5. Flutter Environment & Android APK Build

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```
   Set `APPS_SCRIPT_BASE_URL` to your deployed `/exec` URL.
2. Fetch dependencies and run static checks:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   ```
3. Run on a connected Android device or emulator:
   ```bash
   flutter run
   ```
4. Build the release Android APK:
   ```bash
   flutter build apk --release
   ```
   Output APK path: `build/app/outputs/flutter-apk/app-release.apk`

5. Open the app as Admin → **Settings** to configure:
   - `WhatsAppNumber` (e.g. `03XXXXXXXXX` or `923XXXXXXXXX`)
   - `DeliveryFee`
   - `RestaurantAddress` & `BusinessHours`
   - Prices for `Achaar`, `Raita`, `Salad`, and `Shami` under **Products**.
