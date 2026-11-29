class FuelReceipt {
  const FuelReceipt({
    required this.id,
    required this.tripId,
    required this.liters,
    required this.amount,
    required this.imageUrl,
    required this.submittedAt,
  });

  final String id;
  final String tripId;
  final double liters;
  final double amount;
  final String imageUrl;
  final DateTime submittedAt;

  factory FuelReceipt.fromJson(Map<String, dynamic> json) {
    return FuelReceipt(
      id: json['id'] as String,
      tripId: json['tripId'] as String,
      liters: (json['liters'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tripId': tripId,
      'liters': liters,
      'amount': amount,
      'imageUrl': imageUrl,
      'submittedAt': submittedAt.toIso8601String(),
    };
  }
}
