import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationController extends GetxController {
  // Observable variables
  var currentPosition = Rxn<Position>();
  var currentLocation = Rxn<LatLng>();
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  // Location settings
  var locationAccuracy = LocationAccuracy.high.obs;
  var locationUpdateInterval = 5.0.obs; // seconds

  // Map controller
  var mapController = Rxn<MapController>();

  @override
  void onInit() {
    super.onInit();
    initializeLocation();
    mapController.value = MapController();
  }

  // Initialize location services
  Future<void> initializeLocation() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Check location service status
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        errorMessage.value = 'Location services are disabled. Please enable them in settings.';
        isLoading.value = false;
        return;
      }

      // Check location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          errorMessage.value = 'Location permissions are denied.';
          isLoading.value = false;
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        errorMessage.value = 'Location permissions are permanently denied, we cannot request permissions.';
        isLoading.value = false;
        return;
      }

      // Get current position
      await getCurrentPosition();

      // Start location updates
      startLocationUpdates();

    } catch (e) {
      errorMessage.value = 'Error initializing location: $e';
      debugPrint('Location initialization error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Get current position
  Future<void> getCurrentPosition() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: locationAccuracy.value,
        timeLimit: const Duration(seconds: 10),
      );

      currentPosition.value = position;
      currentLocation.value = LatLng(position.latitude, position.longitude);

      debugPrint('Current position: ${position.latitude}, ${position.longitude}');

    } catch (e) {
      errorMessage.value = 'Error getting current position: $e';
      debugPrint('Get current position error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Start location updates
  void startLocationUpdates() {
    Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: locationAccuracy.value,
        distanceFilter: 10, // meters
        timeLimit: const Duration(seconds: 10),
      ),
    ).listen((Position position) {
      currentPosition.value = position;
      currentLocation.value = LatLng(position.latitude, position.longitude);
      debugPrint('Location updated: ${position.latitude}, ${position.longitude}');
    });
  }

  // Center map on current location
  void centerMapOnCurrentLocation() {
    if (currentLocation.value != null && mapController.value != null) {
      mapController.value!.move(currentLocation.value!, 15.0);
    } else if (currentLocation.value == null) {
      Get.snackbar(
        'Location Not Available',
        'Please wait for GPS to get your location or refresh manually.',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  // Zoom in
  void zoomIn() {
    if (mapController.value != null) {
      final currentZoom = mapController.value!.camera.zoom;
      final currentCenter = mapController.value!.camera.center;
      mapController.value!.move(currentCenter, currentZoom + 1);
    }
  }

  // Zoom out
  void zoomOut() {
    if (mapController.value != null) {
      final currentZoom = mapController.value!.camera.zoom;
      final currentCenter = mapController.value!.camera.center;
      mapController.value!.move(currentCenter, currentZoom - 1);
    }
  }

  // Update location accuracy
  void updateLocationAccuracy(LocationAccuracy accuracy) {
    locationAccuracy.value = accuracy;
    startLocationUpdates(); // Restart with new accuracy
  }

  // Get last known position
  Future<void> getLastKnownPosition() async {
    try {
      Position? position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        currentPosition.value = position;
        currentLocation.value = LatLng(position.latitude, position.longitude);
        debugPrint('Last known position: ${position.latitude}, ${position.longitude}');
      }
    } catch (e) {
      debugPrint('Error getting last known position: $e');
    }
  }

  // Calculate distance between two points
  double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  // Open location settings
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
    await openAppSettings();
  }

  // Open app settings
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  // Refresh location
  Future<void> refreshLocation() async {
    await getCurrentPosition();
  }

  // Get location provider type
  String getLocationProvider() {
    if (currentPosition.value == null) return 'Unknown';

    // Check if location is from GPS or Network
    if (currentPosition.value!.accuracy < 100) {
      return 'GPS (High Accuracy)';
    } else {
      return 'Network Provider';
    }
  }

  // Check if location is enabled
  Future<bool> isLocationEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  // Get formatted location string
  String getFormattedLocation() {
    if (currentLocation.value == null) {
      return 'Location not available';
    }

    final lat = currentLocation.value!.latitude;
    final lng = currentLocation.value!.longitude;

    return '${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}';
  }

  @override
  void onClose() {
    // Stop location updates when controller is disposed
    super.onClose();
  }
}