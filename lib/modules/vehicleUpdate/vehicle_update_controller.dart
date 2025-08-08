import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../vehicle_list/vehicleListController.dart';
import '../vehicle_list/vehicleListScreen.dart';

class VehicleUpdateController extends GetxController {
  final Map<String, dynamic> vehicle;

  VehicleUpdateController({required this.vehicle});

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController vehicleNumberController;
  late final TextEditingController modelController;
  late final TextEditingController colorController;

  final ApiService _apiService = ApiService();
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    // Initialize controllers with existing vehicle data
    nameController = TextEditingController(text: vehicle['_name'] ?? '');
    vehicleNumberController = TextEditingController(text: vehicle['_number'] ?? '');
    modelController = TextEditingController(text: vehicle['_model'] ?? '');
    colorController = TextEditingController(text: vehicle['_color'] ?? '');
  }

  @override
  void onClose() {
    nameController.dispose();
    vehicleNumberController.dispose();
    modelController.dispose();
    colorController.dispose();
    super.onClose();
  }

  Future<void> updateVehicle() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await _apiService.updateVehicle(
        token: token,
        vehicleId: vehicle['_id'],
        name: nameController.text.trim(),
        model: modelController.text.trim(),
        color: colorController.text.trim(),
        vehicleNumber: vehicleNumberController.text.trim(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar(
          'Success',
          'Vehicle updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        // Refresh the vehicle list if it's registered
        if (Get.isRegistered<VehicleListController>()) {
          Get.find<VehicleListController>().refreshList();
        }

        // Navigate to vehicle list screen
        Get.off(() => VehicleListScreen());

      } else {
        Get.snackbar(
          'Error',
          response.data['message'] ?? 'Failed to update vehicle',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}