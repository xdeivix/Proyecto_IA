import 'package:app_parking/models/branch.dart';
import 'package:app_parking/models/vehicle.dart';
import 'package:app_parking/models/parking_type.dart';

class AvailabilityResult {
  final Branch branch;
  final ParkingType type;
  final Vehicle vehicle;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;

  AvailabilityResult({
    required this.branch,
    required this.type,
    required this.vehicle,
    required this.startTime,
    required this.endTime,
    required this.duration,
  });
}