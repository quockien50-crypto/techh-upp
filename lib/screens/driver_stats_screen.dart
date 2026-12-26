import 'package:flutter/material.dart';
import 'package:app_client/services/api_service.dart';

class DriverStatsScreen extends StatefulWidget {
  const DriverStatsScreen({super.key});

  @override
  State<DriverStatsScreen> createState() => _DriverStatsScreenState();
}

class _DriverStatsScreenState extends State<DriverStatsScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  Object? _error;
  int? _totalTrips;
  double? _totalDistanceKm;
  double? _fuelLiters;
  int? _fuelReceiptCount;
  int? _incidentCount;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final stats = await _apiService.getDriverStats();
      if (!mounted) return;

      setState(() {
        _totalTrips = (stats['totalTrips'] as num?)?.toInt() ?? 0;
        _totalDistanceKm = (stats['totalDistanceKm'] as num?)?.toDouble() ?? 0.0;
        _fuelLiters = (stats['fuelLiters'] as num?)?.toDouble() ?? 0.0;
        _fuelReceiptCount = (stats['fuelReceiptCount'] as num?)?.toInt() ?? 0;
        _incidentCount = (stats['incidentCount'] as num?)?.toInt() ?? 0;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  String _formatNumber(num value) {
    final rounded = value.round();
    final digits = rounded.toString();
    final result = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        result.write(',');
      }
      result.write(digits[index]);
    }
    return result.toString();
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 16),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
              Icon(Icons.error_outline_rounded, size: 52, color: Colors.red.shade400),
              const SizedBox(height: 12),
              Text('Không thể tải thống kê', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(_error.toString(), textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final double avgFuel = _totalDistanceKm! > 0 ? (_fuelLiters! / (_totalDistanceKm! / 100)) : 0.0;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _buildStatCard(
                icon: Icons.route_outlined,
                label: 'CHUYẾN ĐÃ ĐI',
                value: _formatNumber(_totalTrips!),
                color: Colors.blue,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.speed_outlined,
                label: 'TỔNG KM',
                value: _formatNumber(_totalDistanceKm!),
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildStatCard(
                icon: Icons.local_gas_station_outlined,
                label: 'LÍT NHIÊN LIỆU',
                value: _formatNumber(_fuelLiters!),
                color: Colors.green,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                icon: Icons.receipt_long_outlined,
                label: 'HÓA ĐƠN',
                value: _formatNumber(_fuelReceiptCount!),
                color: Colors.purple,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primary,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                    child: const Icon(Icons.analytics_outlined, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MỨC TIÊU HAO TRUNG BÌNH',
                          style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              avgFuel.toStringAsFixed(1),
                              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(bottom: 6, left: 6),
                              child: Text('Lít/100km', style: TextStyle(color: Colors.white, fontSize: 14)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.report_problem_outlined, color: Colors.red),
              ),
              title: const Text('Báo cáo sự cố', style: TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text(
                _incidentCount.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red),
              ),
            ),
          )
        ],
      ),
    );
  }
}
