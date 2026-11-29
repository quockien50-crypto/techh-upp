import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/trip.dart';
import 'package:flutter_application_1/screens/trip_detail_screen.dart';
import 'package:flutter_application_1/services/api_service.dart';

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
              const Icon(Icons.error_outline, size: 44, color: Colors.red),
              const SizedBox(height: 12),
              const Text('Không thể tải danh sách chuyến xe.'),
              const SizedBox(height: 8),
              Text(
                _error.toString(),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadTrips,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }
    if (_trips.isEmpty) {
      return const Center(
        child: Text('Hôm nay chưa có chuyến xe được phân công.'),
      );
    }

    return ListView.builder(
      itemCount: _trips.length,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemBuilder: (context, index) {
        final trip = _trips[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.route_outlined)),
            title: Text(trip.route),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${_formatTime(trip.scheduledAt)} · ${trip.status}\n'
                'Xe ${trip.vehiclePlate}',
              ),
            ),
            isThreeLine: true,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openTrip(trip),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final assignedTrip = _trips.isEmpty ? null : _trips.first;

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  child: Icon(Icons.local_shipping_outlined),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Xe được phân công hôm nay',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        assignedTrip?.vehiclePlate ??
                            (_isLoading
                                ? 'Đang tải thông tin xe...'
                                : 'Chưa có xe'),
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (assignedTrip != null)
                        Text('Tài xế: ${assignedTrip.driverName}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Text(
                'Danh sách chuyến xe',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
        Expanded(child: _buildTripList()),
      ],
    );
  }
}
