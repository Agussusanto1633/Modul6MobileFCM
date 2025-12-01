import 'package:get/get.dart';
import '../controllers/network_location_controller.dart';

/// Binding untuk Network Location Module
class NetworkLocationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NetworkLocationController>(
      () => NetworkLocationController(),
      fenix: true,
    );
  }
}