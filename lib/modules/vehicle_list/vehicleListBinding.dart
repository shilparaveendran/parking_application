
import 'package:get/get.dart';
import 'package:my_parking_app/modules/vehicle_list/vehicleListController.dart';


class VehicleListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<VehicleListController>(() => VehicleListController());
  }
}
