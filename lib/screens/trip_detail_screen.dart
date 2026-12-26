import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_client/models/trip.dart';
import 'package:app_client/services/api_service.dart';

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã bắt đầu chuyến xe'),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã kết thúc chuyến xe'),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
    return '$day/$month/${local.year} lúc $hour:$minute';
  }

  Widget _buildStartForm() {
    return Form(
      key: _startFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ghi nhận Km đầu chuyến',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _startKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Số Km đầu chuyến',
              prefixIcon: Icon(Icons.speed_rounded),
              suffixText: 'km',
            ),
            validator: _validateKm,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _isSaving ? null : _startTrip,
            icon: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.play_arrow_rounded),
            label: const Text('BẮT ĐẦU CHUYẾN XE'),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Km đầu chuyến đã ghi nhận: ${_formatKm(_startKm!)} km',
                  style: TextStyle(
                    color: Colors.blue.shade900,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _endKmController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            decoration: const InputDecoration(
              labelText: 'Số Km cuối chuyến',
              prefixIcon: Icon(Icons.flag_rounded),
              suffixText: 'km',
            ),
            validator: _validateEndKm,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: _isCompleted
                ? FilledButton.styleFrom(backgroundColor: Colors.grey)
                : null,
            onPressed: _isSaving || _isCompleted ? null : _finishTrip,
            icon: _isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.flag_rounded),
            label: Text(
              _isCompleted ? 'CHUYẾN ĐÃ HOÀN THÀNH' : 'KẾT THÚC CHUYẾN XE',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locations = _routeLocations();
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chi tiết chuyến xe',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Route Stepper Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ĐIỂM ĐI',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              locations[0],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.trip.originAddress != null && widget.trip.originAddress!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(widget.trip.originAddress!, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 4, top: 4, bottom: 4),
                    child: Container(
                      width: 2,
                      height: widget.trip.originAddress != null ? 36 : 24,
                      color: primaryColor.withValues(alpha: 0.3),
                    ),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ĐIỂM ĐẾN',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              locations[1],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.trip.destinationAddress != null && widget.trip.destinationAddress!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(widget.trip.destinationAddress!, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28),

                  if (widget.trip.goodsType != null && widget.trip.goodsType!.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 18, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Thông tin hàng hóa', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.trip.goodsType!} ${widget.trip.weight != null ? '(${widget.trip.weight} Tấn)' : ''}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              if (widget.trip.goodsCode != null && widget.trip.goodsCode!.isNotEmpty)
                                Text('Mã HĐ: ${widget.trip.goodsCode}', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                  ],

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thời gian dự kiến',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatDateTime(widget.trip.scheduledAt),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Xe vận chuyển',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.trip.vehiclePlate,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Action Card for Start / End Km
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _hasStarted ? _buildEndForm() : _buildStartForm(),
            ),
          ),
        ],
      ),
    );
  }
}
