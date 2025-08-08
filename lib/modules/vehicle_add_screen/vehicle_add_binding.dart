import 'package:get/get.dart';
import 'package:my_parking_app/modules/vehicle_add_screen/vehicle_add_screen.dart';
import 'vehicle_add_controller.dart';

class VehicleAddBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleAddController>(() => VehicleAddController());
    Get.to(() => VehicleAddScreen(), binding: VehicleAddBinding());
  }
}
