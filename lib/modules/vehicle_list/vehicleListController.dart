import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class VehicleListController extends GetxController {
  final ApiService _apiService = ApiService();

  var vehicles = <dynamic>[].obs;
  var isLoading = false.obs;
  var hasMore = true.obs;
  var skip = 0;
  final int limit = 10;

  @override
  void onInit() {
    super.onInit();
    fetchVehicles(reset: true);
  }

  Future<void> fetchVehicles({bool reset = false}) async {
    if (!reset && !hasMore.value) return;
    if (isLoading.value && !reset) return;

    try {
      if (reset) {
        skip = 0;
        vehicles.clear();
        hasMore.value = true;
      }

      isLoading.value = true;

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await _apiService.listVehicles(
        limit: limit,
        skip: skip,
        search: "",
        token: token,
      );

      if (response.statusCode == 201) {
        List data = response.data['data']['list'];
        if (data.isEmpty) {
          hasMore.value = false;
        } else {
          vehicles.addAll(data);
          skip += limit;
          if (data.length < limit) {
            hasMore.value = false;
          }
        }
      } else {
        Get.snackbar('Error', 'Failed to load vehicles');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void refreshList() {
    fetchVehicles(reset: true);
  }

  /// Delete a vehicle
  Future<void> deleteVehicle(String vehicleId) async {
    try {
      bool? shouldDelete = await Get.dialog<bool>(
        AlertDialog(
          title: Text('Delete Vehicle'),
          content: Text('Are you sure you want to delete this vehicle?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text('Delete'),
            ),
          ],
        ),
      );

      if (shouldDelete != true) return;

      Get.dialog(
        Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await _apiService.deleteVehicle(
        token: token,
        vehicleId: vehicleId,
      );

      Get.back();

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Vehicle deleted successfully');
        vehicles.removeWhere((vehicle) => vehicle['_id'] == vehicleId);
      } else {
        Get.snackbar('Error', 'Failed to delete vehicle');
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      Get.snackbar('Error', 'Failed to delete vehicle: ${e.toString()}');
    }
  }
}
