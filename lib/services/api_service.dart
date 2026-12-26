import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:app_client/models/fuel_receipt.dart';
import 'package:app_client/models/maintenance_item.dart';
import 'package:app_client/models/trip.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Đổi thành true nếu muốn chạy offline bằng dữ liệu mẫu không cần bật backend.
  static const bool defaultUseMockData = true;

  // Nếu chạy trên điện thoại thật cùng Wi-Fi, đổi thành IP máy tính (vd: http://192.168.1.10:3000)
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const String _tokenKey = 'auth_token';
  static const String _sampleImageUrl =
      'https://placehold.co/600x800/png?text=Hoa+don+nhien+lieu';

  final bool useMockData;
  final Dio _dio;

  ApiService({bool? useMockData})
    : useMockData = useMockData ?? defaultUseMockData,
      _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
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

  String _formatDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return 'Kết nối máy chủ quá thời gian ($baseUrl)';
    }
    if (e.type == DioExceptionType.connectionError) {
      return 'Không kết nối được Backend ($baseUrl). Hãy kiểm tra đã chạy server chưa.';
    }
    return e.message ?? 'Đã xảy ra lỗi kết nối máy chủ';
  }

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
      if (username != 'taixe@gmail.com' || password != '56502') {
        throw 'Sai tài khoản hoặc mật khẩu, vui lòng nhập lại!';
      }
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

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'username': username, 'password': password},
      );
      final result = _responseMap(response.data);
      final token = result['token'] ?? result['access_token'];
      if (token is String && token.isNotEmpty) {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(_tokenKey, token);
      }
      return result;
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<List<Trip>> getAssignedTrips() async {
    if (useMockData) {
      await _mockDelay();
      return List<Trip>.of(_mockTrips);
    }

    try {
      final response = await _dio.get<Object?>('/trips/assigned');
      return _responseList(response.data)
          .map((item) => Trip.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<Trip> createTrip(Trip trip) async {
    if (useMockData) {
      await _mockDelay();
      _mockTrips.insert(0, trip);
      return trip;
    }

    try {
      final response = await _dio.post<Object?>(
        '/trips',
        data: trip.toJson(),
      );
      return Trip.fromJson(_responseMap(response.data));
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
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

    try {
      final response = await _dio.patch<Object?>(
        '/trips/${Uri.encodeComponent(tripId)}/km',
        data: {
          'currentKm': currentKm,
          if (startKm != null) 'startKm': startKm,
          if (endKm != null) 'endKm': endKm,
          if (status != null) 'status': status,
        },
      );
      return Trip.fromJson(_responseMap(response.data));
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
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

    try {
      final formData = FormData.fromMap({
        'tripId': tripId,
        'liters': liters,
        'amount': amount,
        if (image != null) 'image': await _imagePart(image),
      });
      final response = await _dio.post<Object?>('/fuel-receipts', data: formData);
      return FuelReceipt.fromJson(_responseMap(response.data));
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<Map<String, dynamic>> submitIncident({
    required String tripId,
    required String incidentType,
    required String description,
    double? latitude,
    double? longitude,
    XFile? image,
  }) async {
    if (useMockData) {
      await _mockDelay();
      final incident = {
        'id': 'incident-${DateTime.now().microsecondsSinceEpoch}',
        'tripId': tripId,
        'incidentType': incidentType,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'imageUrl': image == null ? null : _sampleImageUrl,
        'status': 'Đã tiếp nhận',
        'message': 'Sự cố đã được gửi đến điều phối viên',
        'submittedAt': DateTime.now().toIso8601String(),
      };
      _mockIncidents.add(incident);
      return Map<String, dynamic>.of(incident);
    }

    try {
      final formData = FormData.fromMap({
        'tripId': tripId,
        'incidentType': incidentType,
        'description': description,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (image != null) 'image': await _imagePart(image),
      });
      final response = await _dio.post<Object?>('/incidents', data: formData);
      return _responseMap(response.data);
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<List<Map<String, dynamic>>> getIncidents() async {
    if (useMockData) {
      await _mockDelay();
      return List<Map<String, dynamic>>.of(_mockIncidents);
    }

    try {
      final response = await _dio.get<Object?>('/incidents');
      return _responseList(response.data);
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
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

    try {
      final response = await _dio.get<Object?>('/maintenance/schedule');
      return _responseList(response.data)
          .map((item) => MaintenanceItem.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<List<FuelReceipt>> getFuelReceipts() async {
    if (useMockData) {
      await _mockDelay();
      return List<FuelReceipt>.of(_mockFuelReceipts);
    }

    try {
      final response = await _dio.get<Object?>('/fuel-receipts');
      return _responseList(response.data)
          .map((item) => FuelReceipt.fromJson(item))
          .toList();
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<Map<String, dynamic>> getDriverStats() async {
    if (useMockData) {
      await _mockDelay();

      final totalFuel = _mockFuelReceipts.fold<double>(
        0,
        (total, receipt) => total + receipt.liters,
      );

      final totalKm = _mockTrips.fold<double>(
        0,
        (total, trip) {
          if (trip.currentKm > (trip.startKm ?? 0)) {
            return total + (trip.currentKm - (trip.startKm ?? 0));
          }
          return total;
        },
      );

      final double displayKm = totalKm > 0 ? totalKm : 684.5;

      return {
        'driverName': 'Nguyễn Văn Minh',
        'totalTrips': _mockTrips.length,
        'totalDistanceKm': displayKm,
        'fuelLiters': totalFuel,
        'fuelReceiptCount': _mockFuelReceipts.length,
        'incidentCount': _mockIncidents.length,
        'message': 'Thống kê hoạt động tài xế',
      };
    }

    try {
      final response = await _dio.get<Object?>('/drivers/stats');
      return _responseMap(response.data);
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
  }

  Future<bool> deleteFuelReceipt({required String receiptId}) async {
    if (useMockData) {
      await _mockDelay();
      final initialLength = _mockFuelReceipts.length;
      _mockFuelReceipts.removeWhere((receipt) => receipt.id == receiptId);
      return _mockFuelReceipts.length != initialLength;
    }

    try {
      await _dio.delete<Object?>(
        '/fuel-receipts/${Uri.encodeComponent(receiptId)}',
      );
      return true;
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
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

    try {
      final response = await _dio.post<Object?>(
        '/fuel-receipts',
        data: receipt.toJson(),
      );
      return FuelReceipt.fromJson(_responseMap(response.data));
    } on DioException catch (e) {
      throw _formatDioError(e);
    }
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
