import 'package:get/get.dart';
import '../controllers/gps_location_controller.dart';

/// Binding untuk GPS Location Module
class GpsLocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GpsLocationController>(
      () => GpsLocationController(),
      fenix: true,
    );
  }
}