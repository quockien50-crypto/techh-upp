import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/models/trip.dart';
import 'package:flutter_application_1/services/api_service.dart';

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({required this.trip, super.key});

  final Trip trip;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final _startFormKey = GlobalKey<FormState>();
  final _endFormKey = GlobalKey<FormState>();
  final _startKmController = TextEditingController();
  final _endKmController = TextEditingController();
  final ApiService _apiService = ApiService();

  bool _isSaving = false;
  late double? _startKm;

  bool get _hasStarted =>
      _startKm != null ||
      widget.trip.status == 'Đang thực hiện' ||
      widget.trip.status == 'Hoàn thành';

  bool get _isCompleted =>
      widget.trip.endKm != null || widget.trip.status == 'Hoàn thành';

  @override
  void initState() {
    super.initState();
    _startKm = widget.trip.startKm;
    if (_startKm == null && widget.trip.status == 'Đang thực hiện') {
      _startKm = widget.trip.currentKm;
    }
    if (_startKm != null) {
      _startKmController.text = _formatKm(_startKm!);
    }
    if (widget.trip.endKm != null) {
      _endKmController.text = _formatKm(widget.trip.endKm!);
    }
  }

  @override
  void dispose() {
    _startKmController.dispose();
    _endKmController.dispose();
    super.dispose();
  }

  double? _parseKm(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  String _formatKm(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  String? _validateKm(String? value) {
    final km = _parseKm(value);
    if (km == null) {
      return 'Vui lòng nhập số km hợp lệ';
    }
    if (km < 0) {
      return 'Số km không được âm';
    }
    return null;
  }

  String? _validateEndKm(String? value) {
    final basicError = _validateKm(value);
    if (basicError != null) {
      return basicError;
    }
    final endKm = _parseKm(value)!;
    if (_startKm == null) {
      return 'Vui lòng ghi nhận km đầu chuyến trước';
    }
    if (endKm <= _startKm!) {
      return 'Km cuối phải lớn hơn km đầu (${_formatKm(_startKm!)} km)';
    }
    return null;
  }

  Future<void> _startTrip() async {
    if (_isSaving || !_startFormKey.currentState!.validate()) {
      return;
    }
    final startKm = _parseKm(_startKmController.text)!;
    setState(() => _isSaving = true);
    try {
      await _apiService.updateTripKm(
        tripId: widget.trip.id,
        currentKm: startKm,
        startKm: startKm,
        status: 'Đang thực hiện',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã bắt đầu chuyến xe')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể bắt đầu chuyến: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _finishTrip() async {
    if (_isSaving || !_endFormKey.currentState!.validate()) {
      return;
    }
    final endKm = _parseKm(_endKmController.text)!;
    final startKm = _startKm!;
    setState(() => _isSaving = true);
    try {
      await _apiService.updateTripKm(
        tripId: widget.trip.id,
        currentKm: endKm,
        startKm: startKm,
        endKm: endKm,
        status: 'Hoàn thành',
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Đã kết thúc chuyến xe')));
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể kết thúc chuyến: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  List<String> _routeLocations() {
    final parts = widget.trip.route.split(' - ');
    if (parts.length < 2) {
      return [widget.trip.route, 'Chưa cập nhật'];
    }
    return [parts.first.trim(), parts.skip(1).join(' - ').trim()];
  }

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }

  Widget _buildStartForm() {
    return Form(
      key: _startFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _startKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Km đầu chuyến',
              suffixText: 'km',
              border: OutlineInputBorder(),
            ),
            validator: _validateKm,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _isSaving ? null : _startTrip,
            icon: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.play_arrow),
            label: const Text('Bắt đầu chuyến'),
          ),
        ],
      ),
    );
  }

  Widget _buildEndForm() {
    return Form(
      key: _endFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Km đầu chuyến: ${_formatKm(_startKm!)} km'),
          const SizedBox(height: 12),
          TextFormField(
            controller: _endKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Km cuối chuyến',
              suffixText: 'km',
              border: OutlineInputBorder(),
            ),
            validator: _validateEndKm,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _isSaving || _isCompleted ? null : _finishTrip,
            icon: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.flag_outlined),
            label: Text(
              _isCompleted ? 'Chuyến đã hoàn thành' : 'Kết thúc chuyến',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locations = _routeLocations();

    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết chuyến xe')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    icon: Icons.trip_origin,
                    label: 'Điểm lấy hàng',
                    value: locations[0],
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Điểm trả hàng',
                    value: locations[1],
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.schedule,
                    label: 'Thời gian yêu cầu',
                    value: _formatDateTime(widget.trip.scheduledAt),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.info_outline,
                    label: 'Trạng thái chuyến',
                    value: widget.trip.status,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _hasStarted ? _buildEndForm() : _buildStartForm(),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}
