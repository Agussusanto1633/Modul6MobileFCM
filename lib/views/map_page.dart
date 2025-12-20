import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/location_controller.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final LocationController locationController = Get.put(LocationController());

  // Selected destination point
  LatLng? selectedDestination;
  double distanceInKm = 0;
  int estimatedTimeMinutes = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Interaktif'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed('/home'),
        ),
        actions: [
          // Corner Garage button
          if (selectedDestination == null)
            IconButton(
              icon: const Icon(Icons.garage),
              onPressed: () => _navigateToCornerGarage(),
              tooltip: 'Corner Garage',
            ),
          // Clear destination button
          if (selectedDestination != null)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                setState(() {
                  selectedDestination = null;
                  distanceInKm = 0;
                  estimatedTimeMinutes = 0;
                });
              },
              tooltip: 'Hapus Tujuan',
            ),
          // Refresh location button
          Obx(
            () => IconButton(
              icon:
                  locationController.isLoading.value
                      ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                      : const Icon(Icons.refresh),
              onPressed: () => locationController.refreshLocation(),
              tooltip: 'Refresh Location',
            ),
          ),
        ],
      ),

      body: Obx(() {
        if (locationController.isLoading.value &&
            locationController.currentLocation.value == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 20),
                Text('Mendapatkan lokasi Anda...'),
              ],
            ),
          );
        }

        if (locationController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_off, size: 80, color: Colors.red),
                const SizedBox(height: 20),
                Text(
                  locationController.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => locationController.refreshLocation(),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        return Stack(
          children: [
            // Map
            FlutterMap(
              mapController: locationController.mapController.value,
              options: MapOptions(
                initialCenter:
                    locationController.currentLocation.value ??
                    const LatLng(-7.6452, 112.9044), // Default: Pasuruan - Corner Garage
                initialZoom: 15.0,
                minZoom: 3.0,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
                onTap: (tapPosition, point) {
                  _calculateDistance(point);
                },
              ),
              children: [
                // OpenStreetMap Tile Layer
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.cobaareleaseapk',
                  maxZoom: 19,
                ),

                // Polyline Layer (Route Line)
                if (selectedDestination != null &&
                    locationController.currentLocation.value != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [
                          locationController.currentLocation.value!,
                          selectedDestination!,
                        ],
                        strokeWidth: 4.0,
                        color: Colors.blue,
                        gradientColors: [
                          Colors.blue.withValues(alpha: 0.8),
                          Colors.blue.withValues(alpha: 0.4),
                        ],
                        borderStrokeWidth: 2.0,
                        borderColor: Colors.white,
                      ),
                    ],
                  ),

                // Markers Layer
                Obx(() {
                  final markers = <Marker>[];

                  // Current location marker
                  if (locationController.currentLocation.value != null) {
                    markers.add(
                      Marker(
                        point: locationController.currentLocation.value!,
                        width: 80.0,
                        height: 80.0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Pulsing effect
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue.withValues(alpha: 0.3),
                                border: Border.all(
                                  color: Colors.blue.withValues(alpha: 0.5),
                                  width: 2,
                                ),
                              ),
                            ),
                            // Center dot
                            Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Destination marker
                  if (selectedDestination != null) {
                    markers.add(
                      Marker(
                        point: selectedDestination!,
                        width: 60.0,
                        height: 60.0,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Destination pin
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.red.withValues(alpha: 0.9),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.place,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return MarkerLayer(markers: markers);
                }),
              ],
            ),

            // Map Controls
            Positioned(
              right: 16,
              top: 16,
              child: Column(
                children: [
                  // Zoom In
                  FloatingActionButton(
                    heroTag: "zoomIn",
                    mini: true,
                    onPressed: () => locationController.zoomIn(),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    elevation: 4,
                    child: const Icon(Icons.add),
                  ),
                  const SizedBox(height: 8),
                  // Zoom Out
                  FloatingActionButton(
                    heroTag: "zoomOut",
                    mini: true,
                    onPressed: () => locationController.zoomOut(),
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    elevation: 4,
                    child: const Icon(Icons.remove),
                  ),
                  const SizedBox(height: 8),
                  // Center on Current Location
                  FloatingActionButton(
                    heroTag: "centerLocation",
                    mini: true,
                    onPressed:
                        () => locationController.centerMapOnCurrentLocation(),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    child: const Icon(Icons.my_location),
                  ),
                ],
              ),
            ),

            // Location Info Card
            Positioned(
              left: 16,
              right: 16,
              bottom: 90,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.blue.withValues(alpha: 0.9),
                        Colors.blue.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Lokasi Saat Ini',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Obx(() {
                            if (locationController.isLoading.value) {
                              return const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              );
                            }
                            return Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    locationController.currentLocation.value !=
                                            null
                                        ? Colors.green
                                        : Colors.red,
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Obx(() {
                        if (locationController.currentLocation.value != null) {
                          final position =
                              locationController.currentPosition.value!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                locationController.getFormattedLocation(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Akurasi: ${position.accuracy.toStringAsFixed(1)}m | Provider: ${locationController.getLocationProvider()}',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        } else {
                          return const Text(
                            'Menunggu lokasi...',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          );
                        }
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Distance & Time Info Card (shows when destination is selected)
            if (selectedDestination != null)
              Positioned(
                left: 16,
                right: 16,
                top: 100,
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.green.withValues(alpha: 0.9),
                          Colors.green.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.route,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Informasi Rute',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'Rute Aktif',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Jarak:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${distanceInKm.toStringAsFixed(2)} km',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi Waktu:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '$estimatedTimeMinutes menit',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Arah:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.navigation,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _getDirection(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),






                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Kecepatan Rata-rata:',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const Text(
                              '40 km/jam',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Google Maps Navigation Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => _openGoogleMapsNavigation(),
                            icon: const Icon(Icons.map, color: Colors.white),
                            label: const Text(
                              'Navigasi dengan Google Maps',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Instructions
            if (selectedDestination == null)
              Positioned(
                left: 16,
                right: 16,
                top: 100,
                child: Card(
                  elevation: 4,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.orange.withValues(alpha: 0.1),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tap di mana saja pada peta untuk melihat jarak dan estimasi waktu tempuh',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  // Get direction from current location to destination
  String _getDirection() {
    if (locationController.currentLocation.value == null ||
        selectedDestination == null) {
      return 'N/A';
    }

    final currentLat = locationController.currentLocation.value!.latitude;
    final currentLng = locationController.currentLocation.value!.longitude;
    final destLat = selectedDestination!.latitude;
    final destLng = selectedDestination!.longitude;

    final deltaLat = destLat - currentLat;
    final deltaLng = destLng - currentLng;

    // Calculate angle in degrees
    double angle =
        (180 / 3.14159265359) *
        (deltaLng.abs() > 0.0001 || deltaLat.abs() > 0.0001
            ? (deltaLng >= 0
                ? (deltaLat >= 0
                    ? (deltaLat / (deltaLat.abs() + deltaLng.abs())) * 90
                    : 90 + (deltaLng / (deltaLat.abs() + deltaLng.abs())) * 90)
                : (deltaLat < 0
                    ? 180 +
                        (deltaLat.abs() / (deltaLat.abs() + deltaLng.abs())) *
                            90
                    : 270 +
                        (deltaLng.abs() / (deltaLat.abs() + deltaLng.abs())) *
                            90))
            : 0);

    // Simplified direction calculation
    if (deltaLat > 0 && deltaLng.abs() < deltaLat.abs()) {
      return 'Utara';
    } else if (deltaLat < 0 && deltaLng.abs() < deltaLat.abs()) {
      return 'Selatan';
    } else if (deltaLng > 0 && deltaLat.abs() < deltaLng.abs()) {
      return 'Timur';
    } else if (deltaLng < 0 && deltaLat.abs() < deltaLng.abs()) {
      return 'Barat';
    } else if (deltaLat > 0 && deltaLng > 0) {
      return 'Timur Laut';
    } else if (deltaLat > 0 && deltaLng < 0) {
      return 'Barat Laut';
    } else if (deltaLat < 0 && deltaLng > 0) {
      return 'Tenggara';
    } else if (deltaLat < 0 && deltaLng < 0) {
      return 'Barat Daya';
    }
    return 'N/A';
  }

  // Calculate distance when user taps on map
  void _calculateDistance(LatLng destination) {
    if (locationController.currentLocation.value == null) {
      Get.snackbar(
        'Error',
        'Tunggu hingga lokasi Anda ditemukan',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final distance = locationController.calculateDistance(
      locationController.currentLocation.value!,
      destination,
    );

    setState(() {
      selectedDestination = destination;
      distanceInKm = distance / 1000; // Convert to km
      estimatedTimeMinutes =
          (distance / 1000 / 40 * 60).round(); // Assuming 40 km/h average speed
    });

    // Center map to show both points
    final bounds = LatLngBounds.fromPoints([
      locationController.currentLocation.value!,
      destination,
    ]);

    locationController.mapController.value?.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(50)),
    );
  }

  // Navigate to Corner Garage
  void _navigateToCornerGarage() {
    if (locationController.currentLocation.value == null) {
      Get.snackbar(
        'Error',
        'Tunggu hingga lokasi Anda ditemukan',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Corner Garage coordinates (Pasuruan)
    final cornerGarageLocation = const LatLng(-7.6452, 112.9044);

    // Set as destination and calculate distance
    setState(() {
      selectedDestination = cornerGarageLocation;
    });

    _calculateDistance(cornerGarageLocation);

    // Show confirmation
    Get.snackbar(
      '✅ Corner Garage',
      'Tujuan diatur ke Corner Garage',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );

    // Center map to show both points with good padding
    final bounds = LatLngBounds.fromPoints([
      locationController.currentLocation.value!,
      cornerGarageLocation,
    ]);

    locationController.mapController.value?.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.all(80),
      ),
    );
  }

  // Open Google Maps navigation to destination
  Future<void> _openGoogleMapsNavigation() async {
    if (selectedDestination == null || locationController.currentLocation.value == null) {
      Get.snackbar(
        'Error',
        'Pilih tujuan terlebih dahulu',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    final origin = locationController.currentLocation.value!;
    final destination = selectedDestination!;

    try {
      // Check if destination is Corner Garage
      final isCornerGarage = (destination.latitude == -7.6452 && destination.longitude == 112.9044);

      String googleMapsUrl;

      if (isCornerGarage) {
        // Use the specific Google Maps URL for Corner Garage
        googleMapsUrl = 'https://maps.app.goo.gl/pBMKWKnWj9gAM2rw7';
      } else {
        // Create Google Maps URL for custom destination
        googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&travelmode=driving';
      }

      if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
        await launchUrl(
          Uri.parse(googleMapsUrl),
          mode: LaunchMode.externalApplication,
        );

        Get.snackbar(
          '✅ Membuka Google Maps',
          isCornerGarage ? 'Navigasi ke Corner Garage' : 'Navigasi ke tujuan',
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );
      } else {
        Get.snackbar(
          'Error',
          'Tidak dapat membuka Google Maps',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal membuka Google Maps: $e',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
