import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/permission_request_model.dart';

class PermissionsFirestoreDataSource {
  final FirebaseFirestore _db;

  PermissionsFirestoreDataSource(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('permission_requests');

  Future<List<PermissionRequestModel>> getPermissions() async {
    final snap = await _col.orderBy('date', descending: true).limit(50).get();
    return snap.docs
        .map((d) => PermissionRequestModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<PermissionRequestModel> createPermission(
      PermissionRequestModel perm) async {
    final docRef = await _col.add(perm.toJson());
    return PermissionRequestModel.fromJson({
      ...perm.toJson(),
      'id': docRef.id,
    });
  }

  Future<void> updatePermissionStatus(
      String id, String status, String approvedBy) async {
    await _col.doc(id).update({
      'status': status,
      'approved_by': approvedBy,
    });
  }

  Future<List<PermissionRequestModel>> getPermissionsByDate(String date) async {
    final snap = await _col
        .where('date', isEqualTo: date)
        .where('status', isEqualTo: 'approved')
        .get();
    return snap.docs
        .map((d) =>
            PermissionRequestModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<int> countMonthlyVacations(
      String employeeId, String yearMonth) async {
    final startDate = '$yearMonth-01';
    final endDate = '$yearMonth-31';
    final snap = await _col
        .where('employee_id', isEqualTo: employeeId)
        .where('permission_type', isEqualTo: 'vacation')
        .where('status', isEqualTo: 'approved')
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .get();
    return snap.docs.length;
  }

  Future<List<PermissionRequestModel>> getAllPermissions() async {
    final snap =
        await _col.orderBy('date', descending: true).limit(100).get();
    return snap.docs
        .map((d) =>
            PermissionRequestModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<List<PermissionRequestModel>> getPermissionsByDateRange(
      String startDate, String endDate) async {
    final snap = await _col
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .where('status', isEqualTo: 'approved')
        .get();
    return snap.docs
        .map((d) =>
            PermissionRequestModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }
}
