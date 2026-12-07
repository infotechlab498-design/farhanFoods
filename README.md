# Farhan Foods — Restaurant Ordering App & Admin Dashboard (Flutter)

A complete **Flutter & Dart (Material 3)** single-restaurant mobile ordering application and admin dashboard for **Farhan Foods**, backed by **Firebase Authentication**, **Firebase Cloud Messaging**, **Google Sheets via Google Apps Script**, and **WhatsApp Click-to-Chat**.

---

## Project Structure

```text
lib/
  main.dart                     # App bootstrap (dotenv, Firebase, Riverpod)
  app.dart                      # MaterialApp.router + Material 3 theme
  firebase_options.dart         # FlutterFire config template
  core/
    constants/                  # AppColors, AppConstants, EnvConfig
    routing/app_router.dart     # GoRouter with role-based customer/admin guards
    theme/app_theme.dart        # Reusable Material 3 theme
    utils/                      # Currency/phone formatter, validators, WhatsApp builder, error mapper
    widgets/                    # Brand logo, food image cache, map preview, status badges, state views
  models/                       # Product, Category, CartItem, Order, OrderItem, UserProfile, Notification, Settings, SalesReport
  services/                     # ApiService, AuthService, LocationService, WhatsAppService, NotificationService, LocalStorageService
  repositories/                 # Auth, Product, Order, Customer, Admin repositories
  providers/                    # Riverpod state notifiers
  features/
    authentication/             # Splash, Welcome, Sign Up, Sign In, Forgot Password
    home/                       # Customer Home with search, categories, popular dishes & menu
    products/                   # Product Listing (Our Menu) & Product Details (Half/Full + qty)
    cart/                       # Persistent Cart with Subtotal + Delivery Fee
    checkout/                   # Delivery Address (on-demand GPS + manual fallback), Confirmation, Success + WhatsApp
    orders/                     # My Orders & Order Details (with status timeline)
    profile/                    # Customer Profile, Edit Profile, Saved Addresses, Policies, Logout
    admin_dashboard/            # Responsive Admin Shell, Notification Bell, 9 KPIs, Sales Chart
    admin_orders/               # Admin Orders filters & Order Details (Accept/Reject/Status/Maps)
    admin_products/             # Product Management, Soft Delete, Add/Edit Product + Image Upload
    admin_customers/            # Customer Directory, Order History, Account Enable/Disable
    admin_reports/              # Daily/Weekly/Monthly/Total Sales, Pending vs Completed Revenue, Popular Products
    admin_settings/             # Restaurant Name, WhatsApp Number, Delivery Fee, Categories, Policies
google_apps_script/
  Code.gs                       # Complete Google Apps Script Web App backend
  appsscript.json               # Apps Script V8 manifest
android/                        # Android Gradle & Manifest config (Internet, Location, Notifications, WhatsApp queries)
seed/                           # Initial products & categories JSON seed reference
test/unit_tests.dart            # Dart unit tests
docs/                           # SETUP_GUIDE.md, API_ENDPOINTS.md, TESTING_CHECKLIST.md
```

---

## Build & Environment Notice

> **Important Note on Current Container Environment:**
> This workspace container has Node.js installed and does **not** include the Flutter SDK, Dart SDK, Android SDK, or Gradle (`flutter` and `dart` CLI binaries are unavailable here). Therefore, `flutter pub get`, `flutter test`, `flutter analyze`, and `flutter build apk` have **not** been executed in this container, and Firebase/Google Sheets live connections require your project credentials.
>
> Follow `docs/SETUP_GUIDE.md` on a local machine with Flutter 3.19+ installed to configure Firebase, deploy `google_apps_script/Code.gs`, run `flutter test`, and build the Android APK (`flutter build apk --release`).
