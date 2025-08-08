import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../vehicleUpdate/vehicle_update_screen.dart';
import '../vehicle_list/vehicleListController.dart';
import '../vehicle_add_screen/vehicle_add_screen.dart';


class VehicleListScreen extends StatelessWidget {
  final VehicleListController controller = Get.put(VehicleListController());

  VehicleListScreen({Key? key}) : super(key: key);

  String formatDate(int timestamp) {
    if (timestamp <= 0) return '';
    return DateFormat('dd MMM yyyy, hh:mm a')
        .format(DateTime.fromMillisecondsSinceEpoch(timestamp));
  }

  @override
  Widget build(BuildContext context) {
    final scrollController = ScrollController();

    scrollController.addListener(() {
      if (scrollController.position.pixels ==
          scrollController.position.maxScrollExtent) {
        controller.fetchVehicles();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle List'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.refreshList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue,
        onPressed: () {
          Get.to(() => VehicleAddScreen())?.then((value) {
            if (value == true) {
              controller.refreshList(); // refresh after add
            }
          });
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.vehicles.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.vehicles.isEmpty && !controller.isLoading.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.directions_car, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No vehicles found',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => controller.refreshList(),
                  child: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            controller.refreshList();
          },
          child: ListView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(12),
            itemCount: controller.vehicles.length +
                (controller.hasMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == controller.vehicles.length) {
                return const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final vehicle = controller.vehicles[index];
              return Card(
                color: Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Vehicle details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle['_name'] ?? 'Unknown',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('No: ${vehicle['_number'] ?? ''}'),
                            Text('Color: ${vehicle['_color'] ?? ''}'),
                            Text('Model: ${vehicle['_model'] ?? ''}'),
                            const SizedBox(height: 6),
                            Text(
                              'Created: ${formatDate(vehicle['_createdAt'] ?? 0)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Action buttons
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Get.to(() => VehicleUpdateScreen(vehicle: vehicle))
                                  ?.then((value) {
                                if (value == true) {
                                  controller.refreshList(); // refresh after update
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              controller.deleteVehicle(vehicle['_id']);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
