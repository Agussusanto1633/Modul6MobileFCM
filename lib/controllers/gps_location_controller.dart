import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Controller untuk GPS Location Tracker
/// Menggunakan GPS dengan akurasi tinggi
class GpsLocationController extends GetxController {
  // Observables
  final Rx<Position?> _currentPosition = Rx<Position?>(null);
  final RxBool _isLoading = false.obs;
  final RxString _errorMessage = ''.obs;
  final RxBool _isTracking = false.obs;
  final Rx<LocationPermission> _permissionStatus =
      LocationPermission.denied.obs;

  // FlutterMap Controller
  MapController? _mapController;
  bool _isDisposed = false;

  // Map center position dan zoom
  final Rx<LatLng> _mapCenter = Rx<LatLng>(
    const LatLng(-6.2088, 106.8456), // Jakarta default
  );
  final RxDouble _mapZoom = 15.0.obs;

  // Stream subscription
  StreamSubscription<Position>? _positionSubscription;

  // Getters
  Position? get currentPosition => _currentPosition.value;
  bool get isLoading => _isLoading.value;
  String get errorMessage => _errorMessage.value;
  bool get isTracking => _isTracking.value;
  LocationPermission get permissionStatus => _permissionStatus.value;
  MapController get mapController {
    if (_mapController == null || _isDisposed) {
      try {
        _mapController?.dispose();
      } catch (e) {
        // Ignore error saat dispose
      }
      _mapController = MapController();
      _isDisposed = false;
    }
    return _mapController!;
  }

  bool get isMapControllerReady => _mapController != null && !_isDisposed;
  LatLng get mapCenter => _mapCenter.value;
  double get mapZoom => _mapZoom.value;

  // Computed values
  double? get latitude => _currentPosition.value?.latitude;
  double? get longitude => _currentPosition.value?.longitude;
  double? get accuracy => _currentPosition.value?.accuracy;
  double? get altitude => _currentPosition.value?.altitude;
  double? get speed => _currentPosition.value?.speed;
  DateTime? get timestamp => _currentPosition.value?.timestamp;

  @override
  void onInit() {
    super.onInit();
    _isDisposed = false;
    try {
      _mapController?.dispose();
    } catch (e) {
      // Ignore error
    }
    _mapController = MapController();
    _initializeLocation();
  }

  @override
  void onClose() {
    _isDisposed = true;
    _stopTracking();
    _positionSubscription?.cancel();
    _positionSubscription = null;

    try {
      _mapController?.dispose();
    } catch (e) {
      if (kDebugMode) {
        print('Error disposing map controller: $e');
      }
    } finally {
      _mapController = null;
    }

    super.onClose();
  }

  bool _canUseMapController() {
    return !_isDisposed && _mapController != null;
  }

  Future<void> _initializeLocation() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      // GPS memerlukan GPS service aktif
      bool isEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isEnabled) {
        throw Exception(
          'Location services are disabled. Please enable GPS in Settings.',
        );
      }

      _permissionStatus.value = await Geolocator.checkPermission();

      if (_permissionStatus.value == LocationPermission.denied ||
          _permissionStatus.value == LocationPermission.deniedForever) {
        await requestPermission();
      }

      // Langsung ambil posisi baru
      await getCurrentPosition();

      _isLoading.value = false;
    } catch (e, stackTrace) {
      _errorMessage.value = e.toString();
      _isLoading.value = false;
      if (kDebugMode) {
        print('GPS location initialization error: $e');
        print('Stack trace: $stackTrace');
      }
    }
  }

  Future<void> requestPermission() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      // Cek GPS service dulu
      bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled) {
        throw Exception(
          'Location services are disabled. Please enable GPS in Settings.',
        );
      }

      LocationPermission permission = await Geolocator.requestPermission();
      _permissionStatus.value = permission;

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission denied');
      } else if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      } else {
        _errorMessage.value = '';
        await getCurrentPosition();
      }

      _isLoading.value = false;
    } catch (e, stackTrace) {
      _errorMessage.value = e.toString();
      _isLoading.value = false;
      if (kDebugMode) {
        print('GPS request permission error: $e');
        print('Stack trace: $stackTrace');
      }
    }
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> getCurrentPosition() async {
    try {
      _isLoading.value = true;
      _errorMessage.value = '';

      // Cek GPS service dulu
      bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled) {
        throw Exception(
          'Location services are disabled. Please enable GPS in Settings.',
        );
      }

      // Cek permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      // Gunakan location settings untuk GPS dengan akurasi tinggi
      LocationSettings locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.best, // GPS dengan akurasi terbaik
        distanceFilter: 0, // Update untuk setiap perubahan
      );

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
        timeLimit: const Duration(seconds: 30),
      );

      _currentPosition.value = position;
      _updateMapPosition(position);
      _errorMessage.value = '';
    
      _isLoading.value = false;
    } catch (e, stackTrace) {
      _errorMessage.value = e.toString();
      _isLoading.value = false;
      if (kDebugMode) {
        print('GPS get current position error: $e');
        print('Stack trace: $stackTrace');
      }
    }
  }

  Future<void> getLastKnownPosition() async {
    try {
      Position? position = await Geolocator.getLastKnownPosition();

      if (position != null) {
        _currentPosition.value = position;
        _updateMapPosition(position);
      }
    } catch (e) {
      if (kDebugMode) {
        print('GPS get last known position error: $e');
      }
    }
  }

  Future<void> startTracking() async {
    try {
      // Cek GPS service dulu
      bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled) {
        throw Exception(
          'Location services are disabled. Please enable GPS in Settings to start tracking.',
        );
      }

      // Cek permission dulu
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      _isTracking.value = true;
      _errorMessage.value = '';

      // Gunakan location settings untuk GPS dengan akurasi tinggi
      LocationSettings locationSettings = const LocationSettings(
        accuracy: LocationAccuracy.best, // GPS dengan akurasi terbaik
        distanceFilter: 5, // Update setiap 5 meter
      );

      _positionSubscription?.cancel();
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: locationSettings,
      ).listen(
        (Position position) {
          _currentPosition.value = position;
          _updateMapPosition(position);
        },
        onError: (error) {
          _errorMessage.value = error.toString();
          if (kDebugMode) {
            print('GPS position stream error: $error');
          }
        },
      );
    } catch (e, stackTrace) {
      _errorMessage.value = e.toString();
      _isTracking.value = false;
      if (kDebugMode) {
        print('GPS start tracking error: $e');
        print('Stack trace: $stackTrace');
      }
    }
  }

  void _stopTracking() {
    _isTracking.value = false;
    _positionSubscription?.cancel();
    _positionSubscription = null;
  }

  void stopTracking() {
    _stopTracking();
  }

  void _updateMapPosition(Position position) {
    if (_isDisposed || !_canUseMapController()) return;

    final newCenter = LatLng(position.latitude, position.longitude);
    _mapCenter.value = newCenter;

    try {
      _mapController?.move(newCenter, _mapZoom.value);
    } catch (e) {
      if (kDebugMode) {
        print('Map controller not ready yet: $e');
      }
    }
  }

  void updateMapCenter(LatLng center, double zoom) {
    if (_isDisposed) return;
    _mapCenter.value = center;
    _mapZoom.value = zoom;
  }

  void setZoom(double zoom) {
    if (_isDisposed || !_canUseMapController()) return;

    _mapZoom.value = zoom;
    if (_currentPosition.value != null) {
      try {
        _mapController?.move(
          LatLng(
            _currentPosition.value!.latitude,
            _currentPosition.value!.longitude,
          ),
          zoom,
        );
      } catch (e) {
        if (kDebugMode) {
          print('Map controller not ready for zoom: $e');
        }
      }
    }
  }

  void zoomIn() {
    final newZoom = (_mapZoom.value + 1).clamp(3.0, 18.0);
    setZoom(newZoom);
  }

  void zoomOut() {
    final newZoom = (_mapZoom.value - 1).clamp(3.0, 18.0);
    setZoom(newZoom);
  }

  void moveToCurrentPosition() {
    if (_isDisposed || !_canUseMapController()) return;

    if (_currentPosition.value != null) {
      try {
        final position = _currentPosition.value!;
        final center = LatLng(position.latitude, position.longitude);
        _mapController?.move(center, _mapZoom.value);
        _mapCenter.value = center;
      } catch (e) {
        if (kDebugMode) {
          print('Map controller not ready for move: $e');
        }
      }
    }
  }

  Future<void> refreshPosition() async {
    await getCurrentPosition();
  }

  void resetMapController() {
    try {
      _mapController?.dispose();
    } catch (e) {
      // Ignore error
    }
    _mapController = MapController();
    _isDisposed = false;
  }

  Future<void> toggleTracking() async {
    if (_isTracking.value) {
      stopTracking();
    } else {
      await startTracking();
    }
  }

  /// Get error action button info berdasarkan konteks error
  Map<String, dynamic> getErrorAction() {
    final error = _errorMessage.value.toLowerCase();

    // GPS service disabled - buka location settings
    if (error.contains('disabled') ||
        error.contains('enable gps') ||
        error.contains('location services')) {
      return {
        'label': 'Aktifkan GPS',
        'icon': Icons.gps_fixed,
        'action': openLocationSettings,
      };
    }

    // Permission permanently denied - buka app settings
    if (error.contains('permanently denied') ||
        error.contains('deniedforever')) {
      return {
        'label': 'Buka Pengaturan',
        'icon': Icons.settings,
        'action': openAppSettings,
      };
    }

    // Permission denied - request permission
    if (error.contains('permission denied') || error.contains('permission')) {
      return {
        'label': 'Berikan Izin Lokasi',
        'icon': Icons.location_on,
        'action': requestPermission,
      };
    }

    // Timeout - retry
    if (error.contains('timeout')) {
      return {
        'label': 'Coba Lagi',
        'icon': Icons.refresh,
        'action': getCurrentPosition,
      };
    }

    // General error - retry
    return {
      'label': 'Coba Lagi',
      'icon': Icons.refresh,
      'action': getCurrentPosition,
    };
  }
}