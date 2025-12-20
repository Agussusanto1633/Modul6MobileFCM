# Corner Garage - Aplikasi Layanan Bengkel

---

## Slide 1: Cover

# **Corner Garage**
### Aplikasi Layanan Bengkel Mobile

**Pemrograman Mobile - Kelas Praktikum**

Dibuat oleh:


Universitas [Nama Universitas]
2025

---

## Slide 2: Overview Project

# **Project Overview**

## Deskripsi Aplikasi
Corner Garage adalah aplikasi mobile layanan bengkel yang menyediakan:
- Pemesanan layanan servis kendaraan
- Pelacakan lokasi bengkel terdekat
- Notifikasi real-time untuk status pesanan
- Manajemen profil pengguna

## Tech Stack
- **Framework**: Flutter 3.x
- **State Management**: GetX
- **Backend**: Supabase (Database & Storage)
- **Authentication**: Supabase Auth
- **Push Notification**: Firebase Cloud Messaging (FCM)
- **Maps**: Flutter Map dengan OpenStreetMap
- **Local Storage**: SharedPreferences & Hive

---

## Slide 3: Modul 1 - Navigasi dan State

# **Modul 1: Navigasi dan State Management**

## Implementasi Navigasi
- **GetX Router**: Menggunakan GetX untuk routing yang clean dan maintainable
- **Named Routes**: Mendefinisikan semua route di satu tempat (`main.dart:300-424`)
- **Page Transitions**: Berbagai animasi transisi (fade, cupertino, rightToLeft)
- **Deep Linking**: Support navigasi berdasarkan notifikasi

```dart
// Contoh routing di main.dart
GetPage(
  name: '/home',
  page: () => const RepairServicePage(),
  transition: Transition.cupertino,
  transitionDuration: const Duration(milliseconds: 300),
)
```

## State Management dengan GetX
- **Reactive Variables**: Menggunakan `.obs` untuk state reaktif
- **Controllers**: Terpisah berdasarkan fitur (ServiceController, AuthController, dll)
- **Dependency Injection**: Menggunakan `Get.put()` untuk lifecycle management

---

## Slide 4: Modul 2 - Responsivitas UI dan Animasi

# **Modul 2: Responsivitas UI & Animasi**

## UI Responsif
- **Adaptive Layout**: Mendeteksi orientasi landscape/portrait (`home_page.dart:138-139`)
- **MediaQuery**: Menggunakan MediaQuery untuk responsive design
- **Dynamic Grid**: Grid layout yang menyesuaikan jumlah kolom
- **Safe Areas**: Menghormati safe areas untuk setiap device

```dart
// Contoh responsive grid
crossAxisCount: isLandscape ? 4 : 2,
childAspectRatio: isLandscape ? 0.95 : 1.1,
```

## Animasi
- **Explicit Animation**: AnimationController untuk pulse dan rotate effect (`home_page.dart:42-91`)
- **Implicit Animation**: AnimatedContainer untuk transisi yang smooth (`home_page.dart:709-710`)
- **Hero Animation**: Untuk transisi antar halaman yang smooth

---

## Slide 5: Modul 3 - API Call dan Async Handling

# **Modul 3: API Call & Async Handling**

## Supabase Integration
- **Real-time Database**: Menggunakan Supabase untuk database real-time
- **CRUD Operations**: Create, Read, Update, Delete operations
- **Streaming**: Real-time updates dengan Supabase streams (`service_controller.dart:271-284`)
- **Error Handling**: Comprehensive error handling dengan user feedback

```dart
// Contoh async API call
Future<void> fetchAllServices() async {
  try {
    isLoading.value = true;
    final response = await _supabase
        .from(_tableName)
        .select()
        .order('created_at', ascending: false);
    services.value = response.map((data) => ServiceModel.fromJson(data)).toList();
  } catch (e) {
    errorMessage.value = e.toString();
  } finally {
    isLoading.value = false;
  }
}
```

## Async Patterns
- **Async/Await**: Menggunakan async/await untuk async operations
- **Future Builders**: UI yang reactive terhadap async operations
- **Stream Builders**: Real-time UI updates

---

## Slide 6: Modul 4 - Penyimpanan Lokal dan Cloud

# **Modul 4: Penyimpanan Lokal & Cloud**

## Local Storage
- **SharedPreferences**: Menyimpan user preferences dan session
- **Hive Database**: Local database untuk structured data
- **Encryption**: Data sensitif di-encrypt sebelum disimpan

## Cloud Storage dengan Supabase
- **User Authentication**: Supabase Auth untuk user management
- **Database**: Supabase PostgreSQL untuk structured data
- **File Storage**: Supabase Storage untuk upload gambar
- **Real-time Sync**: Data sync real-time antar device

```dart
// Contoh local storage initialization
await LocalStorageService.init();
await HiveService.init();

// Contoh cloud storage
await Supabase.initialize(
  url: EnvConfig.supabaseUrl,
  anonKey: EnvConfig.supabaseAnonKey,
);
```

---

## Slide 7: Modul 5 - Location-Aware Features

# **Modul 5: Location-Aware Features**

## GPS Location Tracking
- **High Accuracy GPS**: Menggunakan Geolocator dengan akurasi terbaik (`gps_location_controller.dart:206-207`)
- **Permission Management**: Comprehensive permission handling
- **Background Tracking**: Support untuk background location updates
- **Real-time Updates**: Stream untuk real-time position updates

```dart
// GPS dengan akurasi tinggi
LocationSettings locationSettings = const LocationSettings(
  accuracy: LocationAccuracy.best,
  distanceFilter: 0,
);
```

## Map Integration
- **Flutter Map**: Open-source map solution dengan OpenStreetMap
- **Interactive Maps**: Zoom, pan, dan marker interactions
- **Current Location**: Menampilkan lokasi pengguna real-time
- **Location-based Services**: Mencari bengkel terdekat

## Network Location
- **Fallback Location**: Network-based location sebagai alternatif
- **Location Source Selection**: User dapat memilih sumber lokasi
- **Accuracy Indicators**: Menampilkan akurasi lokasi saat ini

---

## Slide 8: Modul 6 - Push Notification

# **Modul 6: Push Notification**

## Firebase Cloud Messaging (FCM)
- **Push Notifications**: Mengirim notifikasi ke device pengguna
- **Topic Subscriptions**: Subscribe ke notifikasi berdasarkan kategori
- **Custom Sounds**: Support custom notification sounds (`notification_handler.dart:466-509`)
- **Notification Actions**: Action buttons di dalam notifikasi

## Local Notifications
- **Scheduled Notifications**: Menjadwalkan notifikasi lokal
- **Progress Notifications**: Notifikasi dengan progress indicator
- **Notification History**: Menyimpan riwayat notifikasi

```dart
// Contoh notifikasi handler
FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  _handleForegroundMessage(message);
  _localNotification.show(
    notification.hashCode,
    notification.title,
    notification.body,
    NotificationDetails(...),
  );
});
```

## Notification Features
- **Rich Notifications**: Dengan gambar dan action buttons
- **Notification Categories**: Berbagai jenis notifikasi (order, promo, system)
- **Notification Payload**: Data payload untuk deep linking
- **Notification Analytics**: Tracking opened dan dismissed notifications

---

## Slide 9: Demo Aplikasi

# **Demo Corner Garage**

## Fitur Utama
1. **Home Page**: Dashboard dengan daftar layanan
2. **Service Booking**: Pemesanan layanan servis
3. **Real-time Tracking**: Tracking lokasi dan status pesanan
4. **Notifications**: Push notifications untuk update
5. **Profile Management**: Manajemen profil pengguna
6. **Order History**: Riwayat pemesanan

## User Flow
1. Login/Register → 2. Pilih Layanan → 3. Booking → 4. Tracking → 5. Notifikasi

---

## Slide 10: Technical Challenges & Solutions

# **Technical Challenges & Solutions**

## Challenges
1. **Real-time Data Sync**: Menjaga data konsisten antar client
2. **Location Accuracy**: Mendapatkan lokasi yang akurat dengan battery efficient
3. **Notification Reliability**: Memastikan notifikasi terkirim dengan tepat
4. **State Management**: Mengelola complex state dengan clean architecture
5. **Performance**: Maintaining smooth UI dengan complex operations

## Solutions
- **Optimistic Updates**: UI update immediate, backend sync di background
- **Location Strategy**: GPS + Network location fallback
- **Notification Queue**: Local queue untuk retry failed notifications
- **Clean Architecture**: Separation of concerns dengan GetX
- **Lazy Loading**: Load data hanya saat dibutuhkan

---

## Slide 11: Testing & Quality Assurance

# **Testing & Quality Assurance**

## Testing Strategy
- **Unit Testing**: Testing individual functions dan classes
- **Widget Testing**: Testing UI components
- **Integration Testing**: Testing API integration
- **Manual Testing**: End-to-end testing scenarios

## Quality Metrics
- **Code Coverage**: Target >80% coverage
- **Performance**: App startup <3 seconds
- **Memory Usage**: Efficient memory management
- **Crash Rate**: <1% crash rate

---

## Slide 12: Future Enhancements

# **Future Enhancements**

## Planned Features
1. **AI Integration**: Predictive maintenance recommendations
2. **Payment Gateway**: Integration dengan payment processors
3. **Social Features**: Reviews dan ratings
4. **Multi-language Support**: Bahasa Indonesia & English
5. **Offline Mode**: Caching untuk offline access

## Technical Improvements
- **Microservices Architecture**: Scale individual services
- **GraphQL API**: More efficient data fetching
- **Web Version**: Flutter web deployment
- **Analytics Dashboard**: Business intelligence features

---

## Slide 13: Kesimpulan

# **Kesimpulan**

## Learning Outcomes
- ✅ **Modul 1**: Navigasi dan State Management dengan GetX
- ✅ **Modul 2**: Responsive UI dengan Animasi
- ✅ **Modul 3**: API Integration dengan Async Handling
- ✅ **Modul 4**: Local dan Cloud Storage
- ✅ **Modul 5**: Location-Award Features
- ✅ **Modul 6**: Push Notification System

## Key Takeaways
1. **Clean Architecture**: Pentingnya struktur kode yang terorganisir
2. **User Experience**: Fokus pada user experience yang smooth
3. **Real-time Features**: Power dari real-time data synchronization
4. **Best Practices**: Mengikuti Flutter dan GetX best practices

---

## Slide 14: Q&A

# **Terima Kasih!**

## Pertanyaan & Diskusi

### Contact Information
- **Email**: [email@example.com]
- **GitHub**: [github.com/username]
- **LinkedIn**: [linkedin.com/in/username]

### Source Code
Repository: [Link ke GitHub repository]

---

# **Terima Kasih Atas Perhatian Anda!**