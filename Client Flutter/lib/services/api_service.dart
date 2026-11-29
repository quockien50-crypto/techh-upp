import 'package:dio/dio.dart';
import 'package:flutter_application_1/models/fuel_receipt.dart';
import 'package:flutter_application_1/models/maintenance_item.dart';
import 'package:flutter_application_1/models/trip.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const bool useMockData = true;
  static const String baseUrl = 'https://ten-app.onrender.com';

  static const String _tokenKey = 'auth_token';
  static const String _sampleImageUrl =
      'https://placehold.co/600x800/png?text=Hoa+don+nhien+lieu';

  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 90),
          receiveTimeout: const Duration(seconds: 90),
          sendTimeout: const Duration(seconds: 90),
          headers: const {'Accept': 'application/json'},
        ),
      ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final preferences = await SharedPreferences.getInstance();
            final token = preferences.getString(_tokenKey);
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          } catch (error) {
            handler.reject(DioException(requestOptions: options, error: error));
          }
        },
      ),
    );
  }

  final Dio _dio;

  static final List<Trip> _mockTrips = [
    Trip(
      id: 'trip-001',
      driverName: 'Nguyễn Văn Minh',
      vehiclePlate: '51D-123.45',
      route: 'TP.HCM - Bình Dương',
      status: 'Đang thực hiện',
      scheduledAt: DateTime(2026, 11, 30, 8),
      currentKm: 125430,
      startKm: 125430,
    ),
    Trip(
      id: 'trip-002',
      driverName: 'Nguyễn Văn Minh',
      vehiclePlate: '51D-123.45',
      route: 'TP.HCM - Đồng Nai',
      status: 'Chờ khởi hành',
      scheduledAt: DateTime(2026, 12, 1, 7, 30),
      currentKm: 125430,
    ),
  ];

  static final List<FuelReceipt> _mockFuelReceipts = [
    FuelReceipt(
      id: 'fuel-001',
      tripId: 'trip-001',
      liters: 42,
      amount: 1050000,
      imageUrl: _sampleImageUrl,
      submittedAt: DateTime(2026, 11, 29, 9),
    ),
  ];

  static final List<Map<String, dynamic>> _mockIncidents = [];

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    if (useMockData) {
      await _mockDelay();
      const token = 'mock-driver-token';
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_tokenKey, token);
      return {
        'success': true,
        'token': token,
        'driverName': 'Nguyễn Văn Minh',
        'message': 'Đăng nhập thành công',
      };
    }

    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    final result = _responseMap(response.data);
    final token = result['token'] ?? result['access_token'];
    if (token is String && token.isNotEmpty) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_tokenKey, token);
    }
    return result;
  }

  Future<List<Trip>> getAssignedTrips() async {
    if (useMockData) {
      await _mockDelay();
      return List<Trip>.of(_mockTrips);
    }

    final response = await _dio.get<Object?>('/trips/assigned');
    return _responseList(response.data)
        .map((item) => Trip.fromJson(item))
        .toList();
  }

  Future<Trip> updateTripKm({
    required String tripId,
    required double currentKm,
    double? startKm,
    double? endKm,
    String? status,
  }) async {
    if (useMockData) {
      await _mockDelay();
      final index = _mockTrips.indexWhere((trip) => trip.id == tripId);
      if (index == -1) {
        throw StateError('Không tìm thấy chuyến đi $tripId');
      }
      final updatedTrip = _mockTrips[index].copyWith(
        currentKm: currentKm,
        startKm: startKm,
        endKm: endKm,
        status: status,
      );
      _mockTrips[index] = updatedTrip;
      return updatedTrip;
    }

    final response = await _dio.patch<Object?>(
      '/trips/${Uri.encodeComponent(tripId)}/km',
      data: {
        'currentKm': currentKm,
        'startKm': ?startKm,
        'endKm': ?endKm,
        'status': ?status,
      },
    );
    return Trip.fromJson(_responseMap(response.data));
  }

  Future<FuelReceipt> submitFuelReceipt({
    required String tripId,
    required double liters,
    required double amount,
    XFile? image,
  }) async {
    if (useMockData) {
      await _mockDelay();
      final receipt = FuelReceipt(
        id: 'fuel-${DateTime.now().microsecondsSinceEpoch}',
        tripId: tripId,
        liters: liters,
        amount: amount,
        imageUrl: _sampleImageUrl,
        submittedAt: DateTime.now(),
      );
      _mockFuelReceipts.add(receipt);
      return receipt;
    }

    final formData = FormData.fromMap({
      'tripId': tripId,
      'liters': liters,
      'amount': amount,
      if (image != null) 'image': await _imagePart(image),
    });
    final response = await _dio.post<Object?>('/fuel-receipts', data: formData);
    return FuelReceipt.fromJson(_responseMap(response.data));
  }

  Future<Map<String, dynamic>> submitIncident({
    required String tripId,
    required String description,
    XFile? image,
  }) async {
    if (useMockData) {
      await _mockDelay();
      final incident = {
        'id': 'incident-${DateTime.now().microsecondsSinceEpoch}',
        'tripId': tripId,
        'description': description,
        'imageUrl': image == null ? null : _sampleImageUrl,
        'status': 'Đã tiếp nhận',
        'message': 'Sự cố đã được gửi đến điều phối viên',
      };
      _mockIncidents.add(incident);
      return Map<String, dynamic>.of(incident);
    }

    final formData = FormData.fromMap({
      'tripId': tripId,
      'description': description,
      if (image != null) 'image': await _imagePart(image),
    });
    final response = await _dio.post<Object?>('/incidents', data: formData);
    return _responseMap(response.data);
  }

  Future<List<MaintenanceItem>> getMaintenanceSchedule() async {
    if (useMockData) {
      await _mockDelay();
      return [
        MaintenanceItem(
          id: 'maintenance-001',
          vehiclePlate: '51D-123.45',
          title: 'Thay nhớt động cơ',
          dueDate: DateTime(2026, 12, 5),
          dueKm: 126000,
          status: 'Sắp đến hạn',
        ),
        MaintenanceItem(
          id: 'maintenance-002',
          vehiclePlate: '51D-123.45',
          title: 'Kiểm tra phanh',
          dueDate: DateTime(2027, 1, 10),
          dueKm: 128000,
          status: 'Đã lên lịch',
        ),
      ];
    }

    final response = await _dio.get<Object?>('/maintenance/schedule');
    return _responseList(response.data)
        .map((item) => MaintenanceItem.fromJson(item))
        .toList();
  }

  Future<List<FuelReceipt>> getFuelReceipts() async {
    if (useMockData) {
      await _mockDelay();
      return List<FuelReceipt>.of(_mockFuelReceipts);
    }

    final response = await _dio.get<Object?>('/fuel-receipts');
    return _responseList(response.data)
        .map((item) => FuelReceipt.fromJson(item))
        .toList();
  }

  Future<Map<String, dynamic>> getDriverStats() async {
    if (useMockData) {
      await _mockDelay();
      final totalFuel = _mockFuelReceipts.fold<double>(
        0,
        (total, receipt) => total + receipt.liters,
      );
      return {
        'driverName': 'Nguyễn Văn Minh',
        'totalTrips': _mockTrips.length,
        'totalDistanceKm': 684.5,
        'fuelLiters': totalFuel,
        'fuelReceiptCount': _mockFuelReceipts.length,
        'incidentCount': _mockIncidents.length,
        'message': 'Thống kê hoạt động tài xế',
      };
    }

    final response = await _dio.get<Object?>('/drivers/stats');
    return _responseMap(response.data);
  }

  Future<bool> deleteFuelReceipt({required String receiptId}) async {
    if (useMockData) {
      await _mockDelay();
      final initialLength = _mockFuelReceipts.length;
      _mockFuelReceipts.removeWhere((receipt) => receipt.id == receiptId);
      return _mockFuelReceipts.length != initialLength;
    }

    await _dio.delete<Object?>(
      '/fuel-receipts/${Uri.encodeComponent(receiptId)}',
    );
    return true;
  }

  Future<FuelReceipt> restoreFuelReceipt(FuelReceipt receipt) async {
    if (useMockData) {
      await _mockDelay();
      if (_mockFuelReceipts.any((item) => item.id == receipt.id)) {
        throw StateError('Phiếu nhiên liệu ${receipt.id} đã tồn tại');
      }
      _mockFuelReceipts.insert(0, receipt);
      return receipt;
    }

    final response = await _dio.post<Object?>(
      '/fuel-receipts',
      data: receipt.toJson(),
    );
    return FuelReceipt.fromJson(_responseMap(response.data));
  }

  Future<MultipartFile> _imagePart(XFile image) async {
    return MultipartFile.fromBytes(
      await image.readAsBytes(),
      filename: image.name,
    );
  }

  Future<void> _mockDelay() {
    return Future<void>.delayed(const Duration(milliseconds: 800));
  }

  Map<String, dynamic> _responseMap(Object? payload) {
    if (payload is Map<String, dynamic>) {
      final data = payload['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return payload;
    }
    throw const FormatException(
      'API trả về dữ liệu không đúng định dạng object',
    );
  }

  List<Map<String, dynamic>> _responseList(Object? payload) {
    final data = payload is Map<String, dynamic> ? payload['data'] : payload;
    if (data is List) {
      return data.map((item) {
        if (item is Map<String, dynamic>) {
          return item;
        }
        throw const FormatException(
          'API trả về phần tử danh sách không đúng định dạng object',
        );
      }).toList();
    }
    throw const FormatException('API trả về dữ liệu không đúng định dạng list');
  }
}
