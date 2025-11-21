import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/branch.dart';
import '../models/branch_parking_type.dart';

class BranchService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Branch>> getBranches() async {
    final snapshot = await _db.collection('branches').get();

    return snapshot.docs.map((doc) => Branch.fromFirestore(doc)).toList();
  }

  Future<List<BranchParkingType>> getParkingTypes() async {
    final snapshot = await _db.collection('branch_parking_types').get();

    return snapshot.docs.map((doc) => BranchParkingType.fromFirestore(doc)).toList();
  }
}