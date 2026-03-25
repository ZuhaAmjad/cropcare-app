class SensorData {
  final String id;
  final String farmId;
  final DateTime timestamp;
  final double soilMoisture;
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final double soilTemperature;
  final double ph;
  final double ec;

  SensorData({
    required this.id,
    required this.farmId,
    required this.timestamp,
    required this.soilMoisture,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.soilTemperature,
    required this.ph,
    required this.ec,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      id: json['id'],
      farmId: json['farmId'],
      timestamp: DateTime.parse(json['timestamp']),
      soilMoisture: json['soilMoisture'],
      nitrogen: json['nitrogen'],
      phosphorus: json['phosphorus'],
      potassium: json['potassium'],
      soilTemperature: json['soilTemperature'],
      ph: json['ph'],
      ec: json['ec'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'farmId': farmId,
      'timestamp': timestamp.toIso8601String(),
      'soilMoisture': soilMoisture,
      'nitrogen': nitrogen,
      'phosphorus': phosphorus,
      'potassium': potassium,
      'soilTemperature': soilTemperature,
      'ph': ph,
      'ec': ec,
    };
  }
}
