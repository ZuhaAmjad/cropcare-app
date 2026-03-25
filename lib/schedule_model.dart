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
