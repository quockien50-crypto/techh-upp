import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/fuel_receipt.dart';
import 'package:flutter_application_1/services/api_service.dart';

class DriverStatsScreen extends StatefulWidget {
  const DriverStatsScreen({super.key});

  @override
  State<DriverStatsScreen> createState() => _DriverStatsScreenState();
}

class _DriverStatsScreenState extends State<DriverStatsScreen> {
  final ApiService _apiService = ApiService();
  final Set<String> _deletingReceiptIds = {};

  bool _isLoading = true;
  Object? _error;
  int? _totalTrips;
  double? _totalDistanceKm;
  List<FuelReceipt> _receipts = [];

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
      if (!mounted) {
        return;
      }
      final receipts = await _apiService.getFuelReceipts();
      if (!mounted) {
        return;
      }

      final totalTrips = stats['totalTrips'];
      final totalDistanceKm = stats['totalDistanceKm'];
      if (totalTrips is! num || totalDistanceKm is! num) {
        throw const FormatException(
          'Dữ liệu thống kê thiếu tổng số chuyến hoặc tổng số km',
        );
      }
      receipts.sort(
        (first, second) => second.submittedAt.compareTo(first.submittedAt),
      );
      setState(() {
        _totalTrips = totalTrips.toInt();
        _totalDistanceKm = totalDistanceKm.toDouble();
        _receipts = receipts;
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

  Future<void> _confirmDelete(FuelReceipt receipt) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa phiếu nhiên liệu'),
        content: const Text('Bạn có chắc chắn muốn xóa phiếu này không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (!mounted || shouldDelete != true) {
      return;
    }
    await _deleteReceipt(receipt);
  }

  Future<void> _deleteReceipt(FuelReceipt receipt) async {
    setState(() => _deletingReceiptIds.add(receipt.id));
    try {
      final deleted = await _apiService.deleteFuelReceipt(
        receiptId: receipt.id,
      );
      if (!mounted) {
        return;
      }
      if (!deleted) {
        throw StateError('Không tìm thấy phiếu nhiên liệu ${receipt.id}');
      }
      setState(() {
        _receipts.removeWhere((item) => item.id == receipt.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Đã xóa phiếu nhiên liệu'),
          action: SnackBarAction(
            label: 'Hoàn tác',
            onPressed: () => _undoDelete(receipt),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Không thể xóa phiếu: $error')));
    } finally {
      if (mounted) {
        setState(() => _deletingReceiptIds.remove(receipt.id));
      }
    }
  }

  Future<void> _undoDelete(FuelReceipt receipt) async {
    try {
      final restoredReceipt = await _apiService.restoreFuelReceipt(receipt);
      if (!mounted) {
        return;
      }
      setState(() {
        _receipts.add(restoredReceipt);
        _receipts.sort(
          (first, second) => second.submittedAt.compareTo(first.submittedAt),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã khôi phục phiếu nhiên liệu')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Không thể hoàn tác: $error')));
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

  String _formatDate(DateTime dateTime) {
    final day = dateTime.day.toString().padLeft(2, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    return '$day/$month/${dateTime.year}';
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 10),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 6),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptList() {
    if (_receipts.isEmpty) {
      return const Center(child: Text('Chưa có phiếu nhiên liệu nào.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: _receipts.length,
      itemBuilder: (context, index) {
        final receipt = _receipts[index];
        final isDeleting = _deletingReceiptIds.contains(receipt.id);
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    receipt.imageUrl,
                    width: 84,
                    height: 110,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }
                      final expectedBytes = loadingProgress.expectedTotalBytes;
                      return SizedBox(
                        width: 84,
                        height: 110,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: expectedBytes == null
                                ? null
                                : loadingProgress.cumulativeBytesLoaded /
                                      expectedBytes,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 84,
                      height: 110,
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      child: const Icon(Icons.broken_image_outlined, size: 32),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Phiếu ${receipt.id}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      Text('Chuyến xe: ${receipt.tripId}'),
                      Text('Nhiên liệu: ${receipt.liters} lít'),
                      Text('Số tiền: ${_formatNumber(receipt.amount)} đ'),
                      Text('Ngày nộp: ${_formatDate(receipt.submittedAt)}'),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: isDeleting
                              ? null
                              : () => _confirmDelete(receipt),
                          icon: isDeleting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.delete_outline),
                          label: const Text('Xóa'),
                        ),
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
              const Text('Không thể tải thống kê và phiếu nhiên liệu.'),
              const SizedBox(height: 8),
              Text(
                _error.toString(),
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Thống kê tháng này',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
          child: Row(
            children: [
              _buildStatCard(
                icon: Icons.route_outlined,
                label: 'Tổng số chuyến',
                value: _formatNumber(_totalTrips!),
              ),
              _buildStatCard(
                icon: Icons.speed_outlined,
                label: 'Tổng số km',
                value: '${_formatNumber(_totalDistanceKm!)} km',
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Phiếu nhiên liệu đã nộp',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Expanded(child: _buildReceiptList()),
      ],
    );
  }
}
