import 'package:get/get.dart';
import '../modules/login/loginScreen.dart';
import '../modules/login/login_controller.dart';
import '../modules/vehicle_add_screen/vehicle_add_screen.dart';
import '../modules/vehicle_add_screen/vehicle_add_controller.dart';
import '../modules/vehicle_list/vehicleListScreen.dart';
import '../modules/vehicle_list/vehicleListController.dart';

final List<GetPage> appPages = [
  GetPage(
    name: '/login',
    page: () => LoginScreen(),
    binding: BindingsBuilder(() {
      Get.put(LoginController());
    }),
  ),
  GetPage(
    name: '/vehicleList',
    page: () => VehicleListScreen(),
    binding: BindingsBuilder(() {
      Get.put(VehicleListController());
    }),
  ),
  GetPage(
    name: '/vehicleAdd',
    page: () => VehicleAddScreen(),
    binding: BindingsBuilder(() {
      Get.put(VehicleAddController());
    }),
  ),
];
