class AttendanceRecord {
  final String id;
  final String type; // 'Check-In' or 'Check-Out'
  final DateTime dateTime;
  final double latitude;
  final double longitude;
  final String address;

  AttendanceRecord({
    required this.id,
    required this.type,
    required this.dateTime,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'dateTime': dateTime.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
    };
  }

  // Create from JSON
  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }
    return AttendanceRecord(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
      dateTime: DateTime.tryParse(json['dateTime'] ?? '') ?? DateTime.now(),
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      address: json['address'] ?? '',
    );
  }
}
