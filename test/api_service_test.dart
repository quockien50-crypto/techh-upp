import 'package:app_client/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ApiService Mock Mode Tests', () {
    final apiService = ApiService(useMockData: true);

    test('login returns token and success status', () async {
      final response = await apiService.login(
        username: 'taixe@gmail.com',
        password: '56502',
      );

      expect(response['success'], isTrue);
      expect(response['token'], isNotEmpty);
      expect(response['driverName'], equals('Nguyễn Văn Minh'));
    });

    test('getAssignedTrips returns list of trips', () async {
      final trips = await apiService.getAssignedTrips();

      expect(trips, isNotEmpty);
      expect(trips.first.vehiclePlate, equals('51D-123.45'));
    });

    test('updateTripKm updates trip status and startKm', () async {
      final updatedTrip = await apiService.updateTripKm(
        tripId: 'trip-001',
        currentKm: 125500,
        startKm: 125500,
        status: 'Đang thực hiện',
      );

      expect(updatedTrip.id, equals('trip-001'));
      expect(updatedTrip.currentKm, equals(125500));
      expect(updatedTrip.startKm, equals(125500));
      expect(updatedTrip.status, equals('Đang thực hiện'));
    });

    test('getMaintenanceSchedule returns list of maintenance items', () async {
      final schedule = await apiService.getMaintenanceSchedule();

      expect(schedule, isNotEmpty);
      expect(schedule.first.vehiclePlate, equals('51D-123.45'));
    });

    test('getDriverStats returns stats map', () async {
      final stats = await apiService.getDriverStats();

      expect(stats['driverName'], equals('Nguyễn Văn Minh'));
      expect(stats['totalTrips'], isA<int>());
    });

    test('submitFuelReceipt and deleteFuelReceipt', () async {
      final receipt = await apiService.submitFuelReceipt(
        tripId: 'trip-001',
        liters: 40,
        amount: 1000000,
      );

      expect(receipt.tripId, equals('trip-001'));
      expect(receipt.liters, equals(40));

      final deleted = await apiService.deleteFuelReceipt(receiptId: receipt.id);
      expect(deleted, isTrue);
    });
  });
}
