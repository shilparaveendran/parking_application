import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../vehicle_list/vehicleListScreen.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;
  final ApiService _apiService = ApiService();

  Future<void> login(String mobile, String password) async {
    try {
      isLoading.value = true;
      final response = await _apiService.login(mobile, password);

      if (response.statusCode == 201) {
        final token = response.data['accessToken'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);

        Get.snackbar('Success', 'Login successful');
        Get.offAll(() => VehicleListScreen());
      } else {
        Get.snackbar(
          'Login Failed',
          'Invalid username or password',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Something went wrong',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
