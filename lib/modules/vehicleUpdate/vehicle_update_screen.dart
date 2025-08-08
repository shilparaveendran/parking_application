import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'vehicle_update_controller.dart';

class VehicleUpdateScreen extends StatelessWidget {
  final Map<String, dynamic> vehicle;

  const VehicleUpdateScreen({Key? key, required this.vehicle}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final VehicleUpdateController controller =
    Get.put(VehicleUpdateController(vehicle: vehicle));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Vehicle'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Obx(() => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: controller.formKey,
          child: ListView(
            children: [
              // Vehicle Name Field
              TextFormField(
                controller: controller.nameController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Name',
                  hintText: 'Enter vehicle name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.directions_car),
                ),
                validator: (value) =>
                value!.trim().isEmpty ? 'Please enter vehicle name' : null,
              ),
              const SizedBox(height: 16),

              // Vehicle Number Field
              TextFormField(
                controller: controller.vehicleNumberController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Number',
                  hintText: 'Enter vehicle number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.confirmation_number),
                ),
                validator: (value) => value!.trim().isEmpty
                    ? 'Please enter vehicle number'
                    : null,
              ),
              const SizedBox(height: 16),

              // Vehicle Model Field
              TextFormField(
                controller: controller.modelController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Model',
                  hintText: 'Enter vehicle model',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.category),
                ),
                validator: (value) =>
                value!.trim().isEmpty ? 'Please enter vehicle model' : null,
              ),
              const SizedBox(height: 16),

              // Vehicle Color Field
              TextFormField(
                controller: controller.colorController,
                decoration: InputDecoration(
                  labelText: 'Vehicle Color',
                  hintText: 'Enter vehicle color',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.palette),
                ),
                validator: (value) =>
                value!.trim().isEmpty ? 'Please enter vehicle color' : null,
              ),
              const SizedBox(height: 24),

              // Update Button
              ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () => controller.updateVehicle(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: controller.isLoading.value
                    ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text('Updating...'),
                  ],
                )
                    : const Text(
                  'Update Vehicle',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }
}
