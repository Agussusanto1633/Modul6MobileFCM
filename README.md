# Demo Aplikasi Flutter dengan Notifikasi dan FCM

Aplikasi Flutter ini mendemonstrasikan implementasi **Firebase Cloud Messaging (FCM)** untuk push notifications dan berbagai fitur lainnya.

## 📋 Fitur Utama

### 1. Sistem Notifikasi
- **Push Notifications** menggunakan Firebase Cloud Messaging (FCM)
- **Local Notifications** untuk notifikasi dalam aplikasi
- **Notification History** untuk melihat riwayat notifikasi
- **Background Notifications** yang dapat diterima saat aplikasi tertutup

### 2. Fitur Lainnya
- Autentikasi dengan Supabase
- Manajemen Todo/Task
- Integrasi dengan maps
- Theme switching (Dark/Light mode)
- Lokasi (GPS & Network)

## 🆕 File-File Baru (Modul 6 - FCM)

### Core Firebase & Notification Files
- `lib/firebase_options.dart` - Konfigurasi Firebase untuk aplikasi
- `lib/main.dart` - Diupdate untuk inisialisasi Firebase dan notification handler
- `firebase.json` - Konfigurasi Firebase project

### Notification Service Files
- `lib/services/notification_handler.dart` - Handler utama untuk notifikasi FCM
- `lib/services/notification_storage.dart` - Service untuk menyimpan riwayat notifikasi
- `app/data/services/notification_handler.dart` - Handler notifikasi di folder app

### Model & Data Files
- `lib/models/notification_model.dart` - Model data untuk notifikasi
- `app/data/models/notification_log_model.dart` - Model untuk log notifikasi
- `app/data/models/notification_log_model.g.dart` - Generated model file

### View & UI Files
- `lib/views/notification_history_page.dart` - Halaman riwayat notifikasi
- `app/modules/notifications/views/notification_history_view.dart` - View riwayat notifikasi (GetX)
- `app/modules/notifications_test/views/notification_test_view.dart` - Halaman testing notifikasi

### Controller & Provider Files
- `lib/controllers/notification_controller.dart` - Controller untuk notifikasi
- `app/data/providers/notification_provider.dart` - Provider untuk state notifikasi
- `app/modules/notifications_test/controllers/notification_test_controller.dart` - Controller untuk testing notifikasi

### Todo Notification Integration
- `lib/services/todo_notification_service.dart` - Service notifikasi khusus untuk todo
- `lib/services/todo_notification_handler.dart` - Handler notifikasi untuk fitur todo
- `lib/controllers/todo_controller.dart` - Controller todo dengan notifikasi

### Configuration Files
- `android/app/google-services.json` - Konfigurasi Firebase untuk Android
- `android/app/build.gradle.kts` - Build configuration untuk FCM
- `android/settings.gradle.kts` - Settings untuk Firebase plugins

## 📦 Dependencies Notification (pubspec.yaml)

```yaml
# Notification Dependencies
firebase_core: ^4.2.1
firebase_messaging: ^16.0.4
flutter_local_notifications: ^17.2.3
uuid: ^4.5.1
timezone: ^0.9.4
```

## 🚀 Cara Setup FCM

### 1. Firebase Project Setup
1. Buat project di [Firebase Console](https://console.firebase.google.com/)
2. Tambahkan aplikasi Android
3. Download `google-services.json` dan tempatkan di `android/app/`

### 2. Android Configuration
- Pastikan `android/app/build.gradle.kts` sudah mengandung:
  ```kotlin
  implementation(platform("com.google.firebase:firebase-bom:33.0.0"))
  implementation("com.google.firebase:firebase-messaging")
  ```

### 3. Notification Channels
Aplikasi otomatis membuat notification channels untuk:
- General notifications
- Todo reminders
- High priority notifications

## 🔧 Cara Penggunaan

### Menerima Notifikasi
1. Buka aplikasi → Otomatis request permission notifikasi
2. Notifikasi akan diterima meskipun aplikasi tertutup
3. Cek riwayat di halaman Notification History

### Testing Notifikasi
1. Gunakan Notification Test Page untuk kirim notifikasi lokal
2. Kirim notifikasi dari Firebase Console untuk test FCM

### Todo Notifications
1. Buat todo baru
2. Notifikasi reminder otomatis dikirim sesuai deadline
3. Update todo akan trigger notifikasi terkait

## 📱 Screenshots
(Add screenshots dari aplikasi di sini)

## 🐛 Troubleshooting

### Notifikasi Tidak Muncul
1. Pastikan permission notifikasi di-allow
2. Cek `google-services.json` sudah benar
3. Verify Firebase project configuration
4. Pastikan app sudah terinstall dengan benar

### Build Error
- Run `flutter clean` dan `flutter pub get`
- Pastikan dependencies versi compatible

## Getting Started

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

**Note**: File-file yang disebutkan di atas adalah file-file baru yang ditambahkan pada Modul 6 untuk implementasi FCM dan sistem notifikasi. File existing dari modul sebelumnya tidak diubah kecuali yang terkait dengan integrasi notifikasi.
