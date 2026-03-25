class Farm {
  final String id;
  final String name;
  final String cropType;
  final double area;
  final DateTime sowingDate;
  final double latitude;
  final double longitude;

  Farm({
    required this.id,
    required this.name,
    required this.cropType,
    required this.area,
    required this.sowingDate,
    required this.latitude,
    required this.longitude,
  });

  factory Farm.fromJson(Map<String, dynamic> json) {
    return Farm(
      id: json['id'],
      name: json['name'],
      cropType: json['cropType'],
      area: json['area'],
      sowingDate: DateTime.parse(json['sowingDate']),
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cropType': cropType,
      'area': area,
      'sowingDate': sowingDate.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
