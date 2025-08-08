import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';

class VehicleListController extends GetxController {
  final ApiService _apiService = ApiService();

  var vehicles = [].obs;
  var isLoading = false.obs;
  var skip = 0;
  final int limit = 10;
  var hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchVehicles();
  }

  /// Fetch vehicles with pagination
  Future<void> fetchVehicles({bool reset = false}) async {
    if (reset) {
      vehicles.clear();
      skip = 0;
      hasMore.value = true;
    }

    if (!hasMore.value) return;

    try {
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

  /// Refresh list (used after create/update/delete)
  void refreshList() {
    vehicles.clear();
    skip = 0;
    hasMore.value = true;
    fetchVehicles();
  }


}
