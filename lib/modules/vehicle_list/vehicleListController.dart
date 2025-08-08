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

  /// Fetch vehicles with pagination
  Future<void> fetchVehicles({bool reset = false}) async {
    // If reset is false and there are no more items, don't fetch
    if (!reset && !hasMore.value) return;

    // Prevent multiple simultaneous requests
    if (isLoading.value && !reset) return;

    try {
      // Reset pagination if needed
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
          // Check if we received fewer items than requested (indicates end of data)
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
      // Show confirmation dialog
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

      // Show loading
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

      // Close loading dialog
      Get.back();

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Vehicle deleted successfully');
        // Remove the vehicle from the local list immediately
        vehicles.removeWhere((vehicle) => vehicle['_id'] == vehicleId);
        // Optionally refresh the entire list to ensure consistency
        // refreshList();
      } else {
        Get.snackbar('Error', 'Failed to delete vehicle');
      }
    } catch (e) {
      // Close loading dialog if it's open
      if (Get.isDialogOpen == true) Get.back();
      Get.snackbar('Error', 'Failed to delete vehicle: ${e.toString()}');
    }
  }
}
