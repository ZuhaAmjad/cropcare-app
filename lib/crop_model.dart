class CropModel {
  final String id;
  final String cropName;
  final double acres;
  final String locationName;
  final double latitude;
  final double longitude;
  final DateTime sowingDate;
  final List devices;

  CropModel({
    required this.id,
    required this.cropName,
    required this.acres,
    required this.locationName,
    required this.latitude,
    required this.longitude,
    required this.sowingDate,
    required this.devices,
  });

  factory CropModel.fromMap(String id, Map<String, dynamic> data) {
    return CropModel(
      id: id,
      cropName: data['cropName'] ?? '',
      acres: (data['acres'] ?? 1.0).toDouble(),
      locationName: data['locationName'] ?? '',
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      sowingDate: (data['sowingDate'] as dynamic).toDate(),
      devices: data['devices'] ?? [],
    );
  }
}

class ScheduleModel {
  final String id;
  final String type; // irrigation, fertilizer, pesticide
  final String title;
  final String description;
  final DateTime date;
  final String quantity;
  final String status; // scheduled / completed

  ScheduleModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.date,
    required this.quantity,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'description': description,
      'quantity': quantity,
      'status': status,
    };
  }
}
