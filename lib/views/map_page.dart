import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../controllers/location_controller.dart';

class MapPage extends StatelessWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final LocationController locationController = Get.put(LocationController());

return Scaffold(
  appBar: AppBar(
    title: const Text('GPS Location Tracker'),
    backgroundColor: Colors.blue,
    foregroundColor: Colors.white,
    elevation: 2,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => Get.offNamed('/home'),
    ),
    actions: [
          // Refresh button
          Obx(() => IconButton(
            icon: locationController.isLoading.value
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
            onPressed: () {
              locationController.refreshLocation();
            },
            tooltip: 'Refresh Location',
          )),
        ],
      ),

      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 4, // Map index
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : Colors.white,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        elevation: 8,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit),
            label: 'CRUD',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.note),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_box),
            label: 'Todos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              Get.offAllNamed('/home');
              break;
            case 1:
              Get.offAllNamed('/crud-test');
              break;
            case 2:
              Get.offAllNamed('/notes');
              break;
            case 3:
              Get.offAllNamed('/todos');
              break;
            case 4:
              // Already on Map
              break;
            case 5:
              Get.offAllNamed('/settings');
              break;
          }
        },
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
                Text('Getting your location...'),
              ],
            ),
          );
        }

        if (locationController.errorMessage.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_off,
                  size: 80,
                  color: Colors.red,
                ),
                const SizedBox(height: 20),
                Text(
                  locationController.errorMessage.value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    locationController.refreshLocation();
                  },
                  child: const Text('Retry'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    locationController.openLocationSettings();
                  },
                  child: const Text('Open Settings'),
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
                initialCenter: locationController.currentLocation.value ??
                               const LatLng(-6.200000, 106.816666), // Default: Jakarta
                initialZoom: 15.0,
                minZoom: 3.0,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
              ),
              children: [
                // OpenStreetMap Tile Layer
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.cobaareleaseapk',
                  maxZoom: 19,
                ),

                // Current Location Marker
                Obx(() {
                  if (locationController.currentLocation.value != null) {
                    return MarkerLayer(
                      markers: [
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
                                  color: Colors.blue.withOpacity(0.3),
                                  border: Border.all(
                                    color: Colors.blue.withOpacity(0.5),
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
                      ],
                    );
                  }
                  return const SizedBox.shrink();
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
                    onPressed: () {
                      locationController.zoomIn();
                    },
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
                    onPressed: () {
                      locationController.zoomOut();
                    },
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
                    onPressed: () {
                      locationController.centerMapOnCurrentLocation();
                    },
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    child: const Icon(Icons.my_location),
                  ),
                  const SizedBox(height: 8),
                  // GPS Location Button
                  FloatingActionButton(
                    heroTag: "gpsLocation",
                    mini: true,
                    onPressed: () {
                      Get.toNamed('/gps-location');
                    },
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    child: const Icon(Icons.gps_fixed),
                  ),
                  const SizedBox(height: 8),
                  // Network Location Button
                  FloatingActionButton(
                    heroTag: "networkLocation",
                    mini: true,
                    onPressed: () {
                      Get.toNamed('/network-location');
                    },
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    child: const Icon(Icons.network_cell),
                  ),
                ],
              ),
            ),

            // Location Info Card
            Positioned(
              left: 16,
              right: 16,
              bottom: 90, // Adjusted for bottom navigation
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
                        Colors.blue.withOpacity(0.9),
                        Colors.blue.withOpacity(0.7),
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
                            'Current Location',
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
                                color: locationController.currentLocation.value != null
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
                          final position = locationController.currentPosition.value!;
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
                                'Accuracy: ${position.accuracy.toStringAsFixed(1)}m | Provider: ${locationController.getLocationProvider()}',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          );
                        } else {
                          return const Text(
                            'Waiting for location...',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          );
                        }
                      }),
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
}