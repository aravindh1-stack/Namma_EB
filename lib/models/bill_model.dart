class BillModel {
  final String id;
  final String userId;
  final int units;
  final String tariffType; // 'Domestic', 'Commercial', 'Industrial'
  final double billAmount;
  final DateTime dateTime;
  final String connectionName;
  final String? serviceNumber;
  final List<String> breakDownLines;

  BillModel({
    required this.id,
    required this.userId,
    required this.units,
    required this.tariffType,
    required this.billAmount,
    required this.dateTime,
    required this.connectionName,
    this.serviceNumber,
    required this.breakDownLines,
  });

  factory BillModel.fromJson(Map<String, dynamic> json) {
    return BillModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      units: json['units'] ?? 0,
      tariffType: json['tariffType'] ?? 'Domestic',
      billAmount: (json['billAmount'] ?? 0.0).toDouble(),
      dateTime: json['dateTime'] != null
          ? DateTime.parse(json['dateTime'])
          : DateTime.now(),
      connectionName: json['connectionName'] ?? 'Home(Main)',
      serviceNumber: json['serviceNumber'],
      breakDownLines: List<String>.from(json['breakDownLines'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'units': units,
        'tariffType': tariffType,
        'billAmount': billAmount,
        'dateTime': dateTime.toIso8601String(),
        'connectionName': connectionName,
        'serviceNumber': serviceNumber,
        'breakDownLines': breakDownLines,
      };
}
