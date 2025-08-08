// main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_parking_app/modules/login/login_binding.dart';
import 'appPages.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Parking App',
      initialRoute: '/login',
      initialBinding: LoginBinding(),
      getPages: appPages,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
    );
  }
}
