import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_record_model.dart';
import '../models/employee_model.dart';

class AttendanceFirestoreDataSource {
  final FirebaseFirestore _db;

  AttendanceFirestoreDataSource(this._db);

  CollectionReference<Map<String, dynamic>> get _employeesCol =>
      _db.collection('employees');

  CollectionReference<Map<String, dynamic>> get _recordsCol =>
      _db.collection('attendance_records');

  Future<List<EmployeeModel>> getEmployees() async {
    final snap = await _employeesCol.where('is_active', isEqualTo: true).get();
    return snap.docs
        .map((d) => EmployeeModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<EmployeeModel?> getEmployeeById(String id) async {
    final doc = await _employeesCol.doc(id).get();
    if (!doc.exists) return null;
    return EmployeeModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<List<AttendanceRecordModel>> getRecordsByDate(String date) async {
    final snap = await _recordsCol.where('date', isEqualTo: date).get();
    return snap.docs
        .map((d) => AttendanceRecordModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<List<AttendanceRecordModel>> getRecordsByEmployee(
      String employeeId) async {
    final snap = await _recordsCol
        .where('employee_id', isEqualTo: employeeId)
        .orderBy('date', descending: true)
        .get();
    return snap.docs
        .map((d) => AttendanceRecordModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<AttendanceRecordModel?> findRecord(
      String employeeId, String date) async {
    final snap = await _recordsCol
        .where('employee_id', isEqualTo: employeeId)
        .where('date', isEqualTo: date)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    final d = snap.docs.first;
    return AttendanceRecordModel.fromJson({...d.data(), 'id': d.id});
  }

  Future<AttendanceRecordModel> createRecord(
      AttendanceRecordModel record) async {
    final docRef = await _recordsCol.add(record.toJson()..remove('id'));
    return AttendanceRecordModel.fromJson({
      ...record.toJson(),
      'id': docRef.id,
    });
  }

  Future<AttendanceRecordModel> updateRecord(
      String id, Map<String, dynamic> updates) async {
    await _recordsCol.doc(id).update(updates);
    final doc = await _recordsCol.doc(id).get();
    return AttendanceRecordModel.fromJson({...doc.data()!, 'id': doc.id});
  }

  Future<EmployeeModel> createEmployee(Map<String, dynamic> data) async {
    final docRef = await _employeesCol.add(data);
    return EmployeeModel.fromJson({...data, 'id': docRef.id});
  }

  Future<void> updateEmployee(String id, Map<String, dynamic> data) async {
    await _employeesCol.doc(id).update(data);
  }

  Future<void> deleteEmployee(String id) async {
    await _employeesCol.doc(id).delete();
  }

  Future<List<EmployeeModel>> getAllEmployees() async {
    final snap = await _employeesCol.get();
    return snap.docs
        .map((d) => EmployeeModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<int> countMonthlyEarlyLeaves(
      String employeeId, String yearMonth) async {
    final startDate = '$yearMonth-01';
    final endDate = '$yearMonth-31';
    final snap = await _recordsCol
        .where('employee_id', isEqualTo: employeeId)
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .get();
    return snap.docs
        .where((d) =>
            d.data()['is_early_leave'] == true ||
            d.data()['status'] == 'early_leave')
        .length;
  }

  Future<List<AttendanceRecordModel>> getRecentRecords(int limit) async {
    final snap = await _recordsCol
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return snap.docs
        .map((d) => AttendanceRecordModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<List<AttendanceRecordModel>> getRecordsByDateRange(
      String startDate, String endDate) async {
    final snap = await _recordsCol
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .get();
    return snap.docs
        .map((d) => AttendanceRecordModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }
}
