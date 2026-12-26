import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_client/models/trip.dart';
import 'package:app_client/services/api_service.dart';

const List<String> vietnameseProvinces = [
  'An Giang', 'Bà Rịa - Vũng Tàu', 'Bắc Giang', 'Bắc Kạn', 'Bạc Liêu', 'Bắc Ninh',
  'Bến Tre', 'Bình Định', 'Bình Dương', 'Bình Phước', 'Bình Thuận', 'Cà Mau',
  'Cần Thơ', 'Cao Bằng', 'Đà Nẵng', 'Đắk Lắk', 'Đắk Nông', 'Điện Biên', 'Đồng Nai',
  'Đồng Tháp', 'Gia Lai', 'Hà Giang', 'Hà Nam', 'Hà Nội', 'Hà Tĩnh', 'Hải Dương',
  'Hải Phòng', 'Hậu Giang', 'Hòa Bình', 'Hưng Yên', 'Khánh Hòa', 'Kiên Giang',
  'Kon Tum', 'Lai Châu', 'Lâm Đồng', 'Lạng Sơn', 'Lào Cai', 'Long An', 'Nam Định',
  'Nghệ An', 'Ninh Bình', 'Ninh Thuận', 'Phú Thọ', 'Phú Yên', 'Quảng Bình',
  'Quảng Nam', 'Quảng Ngãi', 'Quảng Ninh', 'Quảng Trị', 'Sóc Trăng', 'Sơn La',
  'Tây Ninh', 'Thái Bình', 'Thái Nguyên', 'Thanh Hóa', 'Thừa Thiên Huế',
  'Tiền Giang', 'TP.HCM', 'Trà Vinh', 'Tuyên Quang', 'Vĩnh Long', 'Vĩnh Phúc', 'Yên Bái'
];

class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();

  String? _originProvince;
  String? _destProvince;

  final _originAddressController = TextEditingController();
  final _destAddressController = TextEditingController();
  final _goodsTypeController = TextEditingController();
  final _goodsCodeController = TextEditingController();
  final _weightController = TextEditingController();
  final _vehiclePlateController = TextEditingController(text: '51D-123.45'); // Mock default
  final _driverNameController = TextEditingController(text: 'Nguyễn Văn Minh'); // Mock default

  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _originAddressController.dispose();
    _destAddressController.dispose();
    _goodsTypeController.dispose();
    _goodsCodeController.dispose();
    _weightController.dispose();
    _vehiclePlateController.dispose();
    _driverNameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _scheduledDate = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _scheduledTime = time);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_originProvince == null || _destProvince == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn Tỉnh/Thành phố')));
      return;
    }
    if (_scheduledDate == null || _scheduledTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn thời gian dự kiến')));
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final scheduledAt = DateTime(
        _scheduledDate!.year,
        _scheduledDate!.month,
        _scheduledDate!.day,
        _scheduledTime!.hour,
        _scheduledTime!.minute,
      );

      final route = '$_originProvince - $_destProvince';
      final weight = double.tryParse(_weightController.text.replaceAll(',', '.'));

      final newTrip = Trip(
        id: 'trip-${DateTime.now().millisecondsSinceEpoch}',
        driverName: _driverNameController.text.trim(),
        vehiclePlate: _vehiclePlateController.text.trim(),
        route: route,
        status: 'Chờ khởi hành',
        scheduledAt: scheduledAt,
        currentKm: 0.0,
        originAddress: _originAddressController.text.trim(),
        destinationAddress: _destAddressController.text.trim(),
        goodsType: _goodsTypeController.text.trim(),
        goodsCode: _goodsCodeController.text.trim(),
        weight: weight,
      );

      await _apiService.createTrip(newTrip);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã thêm lịch trình chuyến đi mới')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi khi thêm chuyến: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm lịch trình', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Thông tin Tuyến đường
            Text('ĐỊA ĐIỂM & TUYẾN ĐƯỜNG', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _originProvince,
                      decoration: const InputDecoration(labelText: 'Tỉnh/TP Lấy Hàng', prefixIcon: Icon(Icons.my_location)),
                      items: vietnameseProvinces.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (v) => setState(() => _originProvince = v),
                      validator: (v) => v == null ? 'Vui lòng chọn' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _originAddressController,
                      decoration: const InputDecoration(labelText: 'Địa chỉ lấy hàng cụ thể', prefixIcon: Icon(Icons.location_on_outlined)),
                      validator: (v) => v == null || v.isEmpty ? 'Nhập địa chỉ cụ thể' : null,
                    ),
                    const Divider(height: 32),
                    DropdownButtonFormField<String>(
                      initialValue: _destProvince,
                      decoration: const InputDecoration(labelText: 'Tỉnh/TP Trả Hàng', prefixIcon: Icon(Icons.place, color: Colors.redAccent)),
                      items: vietnameseProvinces.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                      onChanged: (v) => setState(() => _destProvince = v),
                      validator: (v) => v == null ? 'Vui lòng chọn' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _destAddressController,
                      decoration: const InputDecoration(labelText: 'Địa chỉ trả hàng cụ thể', prefixIcon: Icon(Icons.location_on_outlined)),
                      validator: (v) => v == null || v.isEmpty ? 'Nhập địa chỉ cụ thể' : null,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Thông tin Hàng hóa
            Text('THÔNG TIN HÀNG HÓA', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _goodsTypeController,
                      decoration: const InputDecoration(labelText: 'Mô tả loại hàng', prefixIcon: Icon(Icons.inventory_2_outlined)),
                      validator: (v) => v == null || v.isEmpty ? 'Nhập loại hàng hóa' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _goodsCodeController,
                            decoration: const InputDecoration(labelText: 'Mã số hàng hóa', prefixIcon: Icon(Icons.qr_code)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                            decoration: const InputDecoration(labelText: 'Trọng lượng', suffixText: 'Tấn'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Thông tin Chuyến xe
            Text('THÔNG TIN ĐIỀU PHỐI', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Ngày dự kiến', prefixIcon: Icon(Icons.calendar_today)),
                              child: Text(_scheduledDate != null
                                ? '${_scheduledDate!.day}/${_scheduledDate!.month}/${_scheduledDate!.year}'
                                : 'Chọn ngày'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: InkWell(
                            onTap: _pickTime,
                            child: InputDecorator(
                              decoration: const InputDecoration(labelText: 'Giờ dự kiến', prefixIcon: Icon(Icons.access_time)),
                              child: Text(_scheduledTime != null
                                ? _scheduledTime!.format(context)
                                : 'Chọn giờ'),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _vehiclePlateController,
                            decoration: const InputDecoration(labelText: 'Biển số xe phân công'),
                            validator: (v) => v == null || v.isEmpty ? 'Bắt buộc' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _driverNameController,
                            decoration: const InputDecoration(labelText: 'Tài xế'),
                            validator: (v) => v == null || v.isEmpty ? 'Bắt buộc' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _isSubmitting ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save_rounded),
              label: const Text('TẠO CHUYẾN XE MỚI'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
