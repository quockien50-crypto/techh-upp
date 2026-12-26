import 'package:flutter/material.dart';
import 'package:app_client/models/trip.dart';
import 'package:app_client/screens/trip_detail_screen.dart';
import 'package:app_client/screens/add_trip_screen.dart';
import 'package:app_client/services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  Object? _error;
  List<Trip> _trips = [];

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final trips = await _apiService.getAssignedTrips();
      if (!mounted) {
        return;
      }
      setState(() {
        _trips = trips;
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

  Future<void> _openTrip(Trip trip) async {
    final shouldReload = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => TripDetailScreen(trip: trip)),
    );
    if (!mounted) {
      return;
    }
    if (shouldReload == true) {
      await _loadTrips();
    }
  }

  Future<void> _openAddTrip() async {
    final shouldReload = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (_) => const AddTripScreen()),
    );
    if (!mounted) return;
    if (shouldReload == true) {
      await _loadTrips();
    }
  }

  ({Color bg, Color text}) _statusStyle(String status) {
    switch (status) {
      case 'Đang thực hiện':
        return (bg: Colors.blue.shade50, text: Colors.blue.shade700);
      case 'Chờ khởi hành':
        return (bg: Colors.amber.shade50, text: Colors.amber.shade900);
      case 'Hoàn thành':
        return (bg: Colors.green.shade50, text: Colors.green.shade700);
      default:
        return (bg: Colors.grey.shade100, text: Colors.grey.shade700);
    }
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} lúc $hour:$minute';
  }

  Widget _buildTripList() {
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
              Text(
                'Không thể tải danh sách chuyến xe',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loadTrips,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }
    if (_trips.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Hôm nay chưa có chuyến xe được phân công',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadTrips,
      child: ListView.builder(
        itemCount: _trips.length,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        itemBuilder: (context, index) {
          final trip = _trips[index];
          final badge = _statusStyle(trip.status);

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: InkWell(
              onTap: () => _openTrip(trip),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.alt_route_rounded,
                            color: Theme.of(context).colorScheme.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            trip.route,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badge.bg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            trip.status,
                            style: TextStyle(
                              color: badge.text,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.time_to_leave_outlined, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              'Biển số: ${trip.vehiclePlate}',
                              style: TextStyle(color: Colors.grey.shade800, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.schedule_rounded, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              _formatTime(trip.scheduledAt),
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final assignedTrip = _trips.isEmpty ? null : _trips.first;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Hero Banner for Assigned Vehicle
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryColor, primaryColor.withBlue(160)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.directions_bus_filled_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'XE ĐƯỢC PHÂN CÔNG HÔM NAY',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            assignedTrip?.vehiclePlate ??
                                (_isLoading ? 'Đang tải...' : 'Chưa có xe'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (assignedTrip != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              'Tài xế: ${assignedTrip.driverName}',
                              style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Section Title
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lịch trình chuyến đi',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_trips.isNotEmpty)
                  Text(
                    '${_trips.length} chuyến',
                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                  ),
              ],
            ),
          ),

          Expanded(child: _buildTripList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTrip,
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Thêm lịch trình'),
      ),
    );
  }
}
