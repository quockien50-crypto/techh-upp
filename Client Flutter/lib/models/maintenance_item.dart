class MaintenanceItem {
  const MaintenanceItem({
    required this.id,
    required this.vehiclePlate,
    required this.title,
    required this.dueDate,
    required this.dueKm,
    required this.status,
  });

  final String id;
  final String vehiclePlate;
  final String title;
  final DateTime dueDate;
  final double dueKm;
  final String status;

  factory MaintenanceItem.fromJson(Map<String, dynamic> json) {
    return MaintenanceItem(
      id: json['id'] as String,
      vehiclePlate: json['vehiclePlate'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      dueKm: (json['dueKm'] as num).toDouble(),
      status: json['status'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'vehiclePlate': vehiclePlate,
      'title': title,
      'dueDate': dueDate.toIso8601String(),
      'dueKm': dueKm,
      'status': status,
    };
  }
}
