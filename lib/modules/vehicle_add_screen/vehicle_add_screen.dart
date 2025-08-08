import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';
import '../vehicle_list/vehicleListController.dart';
import '../vehicle_list/vehicleListScreen.dart';

class VehicleAddScreen extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final numberController = TextEditingController();
  final colorController = TextEditingController();
  final modelController = TextEditingController();
  final createdOnController = TextEditingController(); // New Controller

  final ApiService _apiService = ApiService();
  var isLoading = false.obs;

  VehicleAddScreen({Key? key}) : super(key: key);

  InputDecoration borderedField(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(),
    );
  }

  Future<void> selectDateTime(BuildContext context) async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );

      if (time != null) {
        final selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        );

        createdOnController.text = selectedDateTime.toString();
      }
    }
  }

  Future<void> createVehicle() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';

      final response = await _apiService.createVehicle(
        token: token,
        name: nameController.text.trim(),
        number: numberController.text.trim(),
        color: colorController.text.trim(),
        model: modelController.text.trim(),
        createdOn: createdOnController.text.trim(), // Optional: if your API accepts it
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar('Success', 'Vehicle added successfully');

        if (Get.isRegistered<VehicleListController>()) {
          Get.find<VehicleListController>().refreshList();
        }

        Navigator.pushReplacement(
          Get.context!,
          MaterialPageRoute(
            builder: (context) => VehicleListScreen(),
          ),
        );
      } else {
        Get.snackbar('Error', 'Failed to add vehicle');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Add Vehicle')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Obx(() => ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: borderedField('Vehicle Name'),
                validator: (value) => value!.isEmpty ? 'Enter vehicle name' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: numberController,
                decoration: borderedField('Vehicle Number'),
                validator: (value) => value!.isEmpty ? 'Enter vehicle number' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: colorController,
                decoration: borderedField('Color'),
                validator: (value) => value!.isEmpty ? 'Enter vehicle color' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: modelController,
                decoration: borderedField('Model Year'),
                validator: (value) => value!.isEmpty ? 'Enter model year' : null,
              ),
              SizedBox(height: 12),
              GestureDetector(
                onTap: () => selectDateTime(context),
                child: AbsorbPointer(
                  child: TextFormField(
                    controller: createdOnController,
                    decoration: borderedField('Created On'),
                    validator: (value) => value!.isEmpty ? 'Select date & time' : null,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              isLoading.value
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => createVehicle(),
                child: const Text(
                  'Add Vehicle',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }
}
