
class VehicleType {
  final String id;
  final String name;
  final double hourlyRate;

  VehicleType({required this.id, required this.name, required this.hourlyRate});

  factory VehicleType.fromFirestore(Map<String, dynamic> data, String id) {
    return VehicleType(
      id: id,
      name: data['name'] ?? '',
      hourlyRate: (data['hourly_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}