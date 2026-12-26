import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_client/services/api_service.dart';
import 'package:app_client/models/fuel_receipt.dart';
import 'package:app_client/models/trip.dart';

class FuelReceiptsScreen extends StatefulWidget {
  const FuelReceiptsScreen({super.key});

  @override
  State<FuelReceiptsScreen> createState() => _FuelReceiptsScreenState();
}

class _FuelReceiptsScreenState extends State<FuelReceiptsScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<FuelReceipt> _receipts = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final receipts = await _apiService.getFuelReceipts();
      if (!mounted) return;
      receipts.sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
      setState(() {
        _receipts = receipts;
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

  void _showAddReceiptDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _AddFuelReceiptSheet(
        onSubmitted: () {
          Navigator.pop(context);
          _loadReceipts();
        },
      ),
    );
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

  String _formatDate(DateTime dateTime) {
    final dt = dateTime.toLocal();
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  Widget _buildReceiptList() {
    if (_receipts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Chưa có phiếu nhiên liệu nào.',
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _receipts.length,
      itemBuilder: (context, index) {
        final receipt = _receipts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    receipt.imageUrl,
                    width: 80,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, error, stackTrace) => Container(
                      width: 80, height: 100, color: Colors.grey.shade200,
                      child: const Icon(Icons.image_not_supported, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phiếu ${receipt.id.split('-').last}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.route_outlined, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(receipt.tripId, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.local_gas_station_rounded, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${receipt.liters} lít - ${_formatNumber(receipt.amount)}đ',
                            style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(_formatDate(receipt.submittedAt), style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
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
                  onRefresh: _loadReceipts,
                  child: _buildReceiptList(),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReceiptDialog,
        icon: const Icon(Icons.add_photo_alternate_rounded),
        label: const Text('Nộp hóa đơn'),
      ),
    );
  }
}

class _AddFuelReceiptSheet extends StatefulWidget {
  final VoidCallback onSubmitted;
  const _AddFuelReceiptSheet({required this.onSubmitted});

  @override
  State<_AddFuelReceiptSheet> createState() => _AddFuelReceiptSheetState();
}

class _AddFuelReceiptSheetState extends State<_AddFuelReceiptSheet> {
  final _formKey = GlobalKey<FormState>();
  final _litersController = TextEditingController();
  final _amountController = TextEditingController();
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  bool _isSubmitting = false;
  XFile? _selectedImage;
  Trip? _selectedTrip;
  List<Trip> _assignedTrips = [];
  bool _isLoadingTrips = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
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
    if (!_formKey.currentState!.validate() || _selectedTrip == null || _selectedImage == null) {
      if (_selectedTrip == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn chuyến xe')));
      } else if (_selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chụp ảnh hóa đơn')));
      }
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final liters = double.parse(_litersController.text.replaceAll(',', '.'));
      final pricePerLiter = double.parse(_amountController.text.replaceAll(',', '.'));
      final totalAmount = liters * pricePerLiter;

      await _apiService.submitFuelReceipt(
        tripId: _selectedTrip!.id,
        liters: liters,
        amount: totalAmount,
        image: _selectedImage,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã nộp hóa đơn thành công')));
      widget.onSubmitted();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
      setState(() => _isSubmitting = false);
    }
  }

  String _formatCurrency(num value) {
    return value.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
        );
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
                const Text('Nộp Hóa Đơn Nhiên Liệu', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            if (_isLoadingTrips)
               const Center(child: CircularProgressIndicator())
            else
              DropdownButtonFormField<Trip>(
                initialValue: _selectedTrip,
                decoration: const InputDecoration(labelText: 'Chuyến xe'),
                items: _assignedTrips.map((t) => DropdownMenuItem(value: t, child: Text(t.route))).toList(),
                onChanged: (v) => setState(() => _selectedTrip = v),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _litersController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: const InputDecoration(labelText: 'Số lít', suffixText: 'L'),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => v == null || v.isEmpty ? 'Nhập số lít' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: const InputDecoration(labelText: 'Giá 1 lít', suffixText: 'VNĐ/L'),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => v == null || v.isEmpty ? 'Nhập giá' : null,
                  ),
                ),
              ],
            ),
            if (_litersController.text.isNotEmpty && _amountController.text.isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tổng tiền thanh toán:', style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold)),
                    Text(
                      '${_formatCurrency((double.tryParse(_litersController.text.replaceAll(',', '.')) ?? 0) * (double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0))} đ',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  border: Border.all(color: Colors.blue.shade200, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(12)
                ),
                child: _selectedImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(File(_selectedImage!.path), fit: BoxFit.cover, width: double.infinity),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt_rounded, size: 32, color: Colors.blue.shade700),
                          const SizedBox(height: 8),
                          Text('Chụp ảnh hóa đơn (Bắt buộc)', style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold)),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('GỬI HÓA ĐƠN'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
