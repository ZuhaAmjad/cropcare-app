class Crop {
  final String id;
  final String name;
  final double idealMoisture;
  final double idealNPK;
  final double idealPH;
  final double idealEC;
  final double idealSoilTemp;

  Crop({
    required this.id,
    required this.name,
    required this.idealMoisture,
    required this.idealNPK,
    required this.idealPH,
    required this.idealEC,
    required this.idealSoilTemp,
  });

  factory Crop.fromJson(Map<String, dynamic> json) {
    return Crop(
      id: json['id'],
      name: json['name'],
      idealMoisture: json['idealMoisture'],
      idealNPK: json['idealNPK'],
      idealPH: json['idealPH'],
      idealEC: json['idealEC'],
      idealSoilTemp: json['idealSoilTemp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'idealMoisture': idealMoisture,
      'idealNPK': idealNPK,
      'idealPH': idealPH,
      'idealEC': idealEC,
      'idealSoilTemp': idealSoilTemp,
    };
  }
}
