import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:app_client/services/api_service.dart';
import 'package:app_client/models/trip.dart';

class IncidentReportScreen extends StatefulWidget {
  const IncidentReportScreen({super.key});

  @override
  State<IncidentReportScreen> createState() => _IncidentReportScreenState();
}

class _IncidentReportScreenState extends State<IncidentReportScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<Map<String, dynamic>> _incidents = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadIncidents();
  }

  Future<void> _loadIncidents() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final incidents = await _apiService.getIncidents();
      if (!mounted) return;

      incidents.sort((a, b) {
        final dateA = DateTime.parse(a['submittedAt'] ?? DateTime.now().toIso8601String());
        final dateB = DateTime.parse(b['submittedAt'] ?? DateTime.now().toIso8601String());
        return dateB.compareTo(dateA);
      });

      setState(() {
        _incidents = incidents;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showAddIncidentDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _AddIncidentSheet(
        onSubmitted: () {
          Navigator.pop(context);
          _loadIncidents();
        },
      ),
    );
  }

  Widget _buildIncidentList() {
    if (_incidents.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline_rounded, size: 60, color: Colors.green.shade400),
            const SizedBox(height: 12),
            Text(
              'Tuyệt vời! Chưa có sự cố nào.',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _incidents.length,
      itemBuilder: (context, index) {
        final incident = _incidents[index];
        final dateStr = incident['submittedAt'];
        String formattedDate = 'Không rõ';
        if (dateStr != null) {
          final dt = DateTime.parse(dateStr).toLocal();
          formattedDate = '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.report_problem_rounded, color: Colors.red),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Chuyến: ${incident['tripId']}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              incident['status'] ?? 'Đã tiếp nhận',
                              style: TextStyle(color: Colors.orange.shade800, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Loại: ${incident['incidentType'] ?? 'Khác'}',
                        style: TextStyle(fontWeight: FontWeight.w600, color: Colors.red.shade700, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        incident['description'] ?? '',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      if (incident['latitude'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Vị trí: ${incident['latitude']}, ${incident['longitude']}',
                            style: const TextStyle(color: Colors.blue, fontSize: 12),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.schedule, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            formattedDate,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Lỗi: $_error'))
              : RefreshIndicator(
                  onRefresh: _loadIncidents,
                  child: _buildIncidentList(),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddIncidentDialog,
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('Báo cáo sự cố'),
      ),
    );
  }
}

class _AddIncidentSheet extends StatefulWidget {
  final VoidCallback onSubmitted;
  const _AddIncidentSheet({required this.onSubmitted});

  @override
  State<_AddIncidentSheet> createState() => _AddIncidentSheetState();
}

class _AddIncidentSheetState extends State<_AddIncidentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  bool _isSubmitting = false;
  XFile? _selectedImage;
  Trip? _selectedTrip;
  List<Trip> _assignedTrips = [];
  bool _isLoadingTrips = true;

  String _selectedIncidentType = 'Hỏng hóc';
  final List<String> _incidentTypes = ['Hỏng hóc', 'Tai nạn', 'Kẹt đường', 'Thời tiết', 'Khác'];

  Position? _currentPosition;
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _loadTrips();
    _getLocation();
  }

  Future<void> _getLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() => _currentPosition = position);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  Future<void> _loadTrips() async {
    try {
      final trips = await _apiService.getAssignedTrips();
      setState(() {
        _assignedTrips = trips;
        if (trips.isNotEmpty) _selectedTrip = trips.first;
        _isLoadingTrips = false;
      });
    } catch (_) {
      setState(() => _isLoadingTrips = false);
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    if (image != null) {
      setState(() {
        _selectedImage = image;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedTrip == null) {
      if (_selectedTrip == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn chuyến xe')));
      }
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _apiService.submitIncident(
        tripId: _selectedTrip!.id,
        incidentType: _selectedIncidentType,
        description: _descController.text,
        latitude: _currentPosition?.latitude,
        longitude: _currentPosition?.longitude,
        image: _selectedImage,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã gửi báo cáo sự cố thành công')),
      );
      widget.onSubmitted();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20, right: 20, top: 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Gửi Báo Cáo Sự Cố', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingTrips)
               const Center(child: CircularProgressIndicator())
            else
              DropdownButtonFormField<Trip>(
                initialValue: _selectedTrip,
                decoration: const InputDecoration(labelText: 'Chuyến xe gặp sự cố'),
                items: _assignedTrips.map((t) => DropdownMenuItem(value: t, child: Text(t.route))).toList(),
                onChanged: (v) => setState(() => _selectedTrip = v),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedIncidentType,
              decoration: const InputDecoration(labelText: 'Loại sự cố'),
              items: _incidentTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedIncidentType = v);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Mô tả chi tiết sự cố', alignLabelWithHint: true),
              maxLines: 3,
              validator: (v) => v == null || v.isEmpty ? 'Vui lòng nhập mô tả' : null,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(12)
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(_selectedImage!.path), fit: BoxFit.cover, width: double.infinity),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_outlined, size: 32, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Chụp ảnh hiện trường', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('GỬI BÁO CÁO'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
