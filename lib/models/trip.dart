class Trip {
  const Trip({
    required this.id,
    required this.driverName,
    required this.vehiclePlate,
    required this.route,
    required this.status,
    required this.scheduledAt,
    required this.currentKm,
    this.startKm,
    this.endKm,
    this.originAddress,
    this.destinationAddress,
    this.goodsType,
    this.goodsCode,
    this.weight,
  });

  final String id;
  final String driverName;
  final String vehiclePlate;
  final String route;
  final String status;
  final DateTime scheduledAt;
  final double currentKm;
  final double? startKm;
  final double? endKm;
  final String? originAddress;
  final String? destinationAddress;
  final String? goodsType;
  final String? goodsCode;
  final double? weight;

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      driverName: json['driverName'] as String,
      vehiclePlate: json['vehiclePlate'] as String,
      route: json['route'] as String,
      status: json['status'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      currentKm: (json['currentKm'] as num).toDouble(),
      startKm: (json['startKm'] as num?)?.toDouble(),
      endKm: (json['endKm'] as num?)?.toDouble(),
      originAddress: json['originAddress'] as String?,
      destinationAddress: json['destinationAddress'] as String?,
      goodsType: json['goodsType'] as String?,
      goodsCode: json['goodsCode'] as String?,
      weight: (json['weight'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driverName': driverName,
      'vehiclePlate': vehiclePlate,
      'route': route,
      'status': status,
      'scheduledAt': scheduledAt.toIso8601String(),
      'currentKm': currentKm,
      'startKm': startKm,
      'endKm': endKm,
      'originAddress': originAddress,
      'destinationAddress': destinationAddress,
      'goodsType': goodsType,
      'goodsCode': goodsCode,
      'weight': weight,
    };
  }

  Trip copyWith({
    String? id,
    String? driverName,
    String? vehiclePlate,
    String? route,
    String? status,
    DateTime? scheduledAt,
    double? currentKm,
    double? startKm,
    double? endKm,
    String? originAddress,
    String? destinationAddress,
    String? goodsType,
    String? goodsCode,
    double? weight,
  }) {
    return Trip(
      id: id ?? this.id,
      driverName: driverName ?? this.driverName,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      route: route ?? this.route,
      status: status ?? this.status,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      currentKm: currentKm ?? this.currentKm,
      startKm: startKm ?? this.startKm,
      endKm: endKm ?? this.endKm,
      originAddress: originAddress ?? this.originAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      goodsType: goodsType ?? this.goodsType,
      goodsCode: goodsCode ?? this.goodsCode,
      weight: weight ?? this.weight,
    );
  }
}
