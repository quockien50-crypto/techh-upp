import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/maintenance_item.dart';
import 'package:flutter_application_1/services/api_service.dart';

class MaintenanceScheduleScreen extends StatefulWidget {
  const MaintenanceScheduleScreen({super.key});

  @override
  State<MaintenanceScheduleScreen> createState() =>
      _MaintenanceScheduleScreenState();
}

class _MaintenanceScheduleScreenState extends State<MaintenanceScheduleScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  Object? _error;
  List<MaintenanceItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await _apiService.getMaintenanceSchedule();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  ({Color color, String label}) _statusFor(MaintenanceItem item) {
    final today = DateTime.now();
    final dueDate = DateTime(
      item.dueDate.year,
      item.dueDate.month,
      item.dueDate.day,
    );
    final daysUntilDue = dueDate
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    final normalizedStatus = item.status.toLowerCase();

    if (daysUntilDue < 0 ||
        normalizedStatus.contains('quá hạn') ||
        normalizedStatus.contains('overdue')) {
      return (color: Colors.red, label: 'Quá hạn');
    }
    if (daysUntilDue <= 30 ||
        normalizedStatus.contains('sắp đến hạn') ||
        normalizedStatus.contains('sắp tới')) {
      return (color: Colors.deepOrange, label: 'Sắp tới');
    }
    return (color: Colors.green, label: item.status);
  }

  String _formatDate(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year}';
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 44, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Không thể tải lịch bảo dưỡng.'),
              const SizedBox(height: 8),
              Text(
                _error.toString(),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadSchedule,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }
    if (_items.isEmpty) {
      return const Center(child: Text('Chưa có hạng mục bảo dưỡng sắp tới.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        final status = _statusFor(item);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.build_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: status.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status.label,
                        style: TextStyle(
                          color: status.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Xe ${item.vehiclePlate}'),
                const SizedBox(height: 6),
                Text('Mốc km kế tiếp: ${item.dueKm.toStringAsFixed(0)} km'),
                const SizedBox(height: 6),
                Text('Ngày dự kiến: ${_formatDate(item.dueDate)}'),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => _buildContent();
}
