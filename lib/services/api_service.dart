import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://parking.api.salonsyncs.com/api/'));

  Future<Response> login(String mobile, String password) async {
    return await _dio.post(
      'machine-test/login',
      data: {
        "mobile": mobile,
        "password": password,
      },
    );
  }

  Future<Response> listVehicles({
    int limit = 10,
    int skip = 0,
    String search = '',
    required String token,
  }) async {
    return await _dio.post(
      'machine-test/list',
      options: Options(headers: {"Authorization": "Bearer $token"}),
      data: {
        "limit": limit,
        "skip": skip,
        "searchingText": search,
      },
    );
  }

  Future<Response> createVehicle({
    required String token,
    required String name,
    required String number,
    required String color,
    required String model,
    required String createdOn, // ✅ New field
  }) async {
    return await _dio.post(
      'machine-test/create',
      options: Options(headers: {"Authorization": "Bearer $token"}),
      data: {
        "name": name,
        "model": model,
        "color": color,
        "vehicleNumber": number,
        "createdOn": createdOn, // ✅ Add to payload
      },
    );
  }

  Future<Response> updateVehicle({
    required String token,
    required String vehicleId,
    required String name,
    required String model,
    required String color,
    required String vehicleNumber,
  }) async {
    return await _dio.put(
      'machine-test/edit',
      options: Options(headers: {"Authorization": "Bearer $token"}),
      data: {
        "vehicleId": vehicleId,
        "name": name,
        "model": model,
        "color": color,
        "vehicleNumber": vehicleNumber,
      },
    );
  }

  Future<Response> deleteVehicle({
    required String token,
    required String vehicleId,
  }) async {
    return await _dio.delete(
      'machine-test/delete',
      options: Options(headers: {"Authorization": "Bearer $token"}),
      data: {
        "vehicleId": vehicleId,
      },
    );
  }
}