import 'package:app_client/models/fuel_receipt.dart';
import 'package:app_client/models/maintenance_item.dart';
import 'package:app_client/models/trip.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Trip Model Tests', () {
    test('Trip.fromJson converts valid JSON correctly', () {
      final json = {
        'id': 'trip-100',
        'driverName': 'Trần Văn A',
        'vehiclePlate': '51H-999.88',
        'route': 'TP.HCM - Cần Thơ',
        'status': 'Chờ khởi hành',
        'scheduledAt': '2026-12-25T08:00:00.000Z',
        'currentKm': 100000.0,
        'startKm': 100000.0,
        'endKm': null,
      };

      final trip = Trip.fromJson(json);

      expect(trip.id, equals('trip-100'));
      expect(trip.driverName, equals('Trần Văn A'));
      expect(trip.vehiclePlate, equals('51H-999.88'));
      expect(trip.route, equals('TP.HCM - Cần Thơ'));
      expect(trip.status, equals('Chờ khởi hành'));
      expect(trip.currentKm, equals(100000.0));
      expect(trip.endKm, isNull);
    });

    test('Trip.copyWith updates fields correctly', () {
      final trip = Trip(
        id: 'trip-1',
        driverName: 'Nguyễn Văn Minh',
        vehiclePlate: '51D-123.45',
        route: 'TP.HCM - Bình Dương',
        status: 'Chờ khởi hành',
        scheduledAt: DateTime(2026, 11, 30, 8),
        currentKm: 125430,
      );

      final updated = trip.copyWith(
        status: 'Đang thực hiện',
        startKm: 125430,
        currentKm: 125430,
      );

      expect(updated.id, equals('trip-1'));
      expect(updated.status, equals('Đang thực hiện'));
      expect(updated.startKm, equals(125430));
      expect(updated.currentKm, equals(125430));
    });
  });

  group('FuelReceipt Model Tests', () {
    test('FuelReceipt.fromJson converts JSON correctly', () {
      final json = {
        'id': 'fuel-101',
        'tripId': 'trip-1',
        'liters': 50.5,
        'amount': 1200000,
        'imageUrl': 'https://example.com/receipt.jpg',
        'submittedAt': '2026-12-20T10:00:00.000Z',
      };

      final receipt = FuelReceipt.fromJson(json);

      expect(receipt.id, equals('fuel-101'));
      expect(receipt.tripId, equals('trip-1'));
      expect(receipt.liters, equals(50.5));
      expect(receipt.amount, equals(1200000));
    });
  });

  group('MaintenanceItem Model Tests', () {
    test('MaintenanceItem.fromJson converts JSON correctly', () {
      final json = {
        'id': 'maint-1',
        'vehiclePlate': '51D-123.45',
        'title': 'Thay nhớt định kỳ',
        'dueDate': '2026-12-30T00:00:00.000Z',
        'dueKm': 130000,
        'status': 'Sắp đến hạn',
      };

      final item = MaintenanceItem.fromJson(json);

      expect(item.id, equals('maint-1'));
      expect(item.vehiclePlate, equals('51D-123.45'));
      expect(item.title, equals('Thay nhớt định kỳ'));
      expect(item.dueKm, equals(130000));
      expect(item.status, equals('Sắp đến hạn'));
    });
  });
}
