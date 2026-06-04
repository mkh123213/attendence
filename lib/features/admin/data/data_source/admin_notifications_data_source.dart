import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_notification_model.dart';

class AdminNotificationsDataSource {
  final FirebaseFirestore _db;

  AdminNotificationsDataSource(this._db);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('admin_notifications');

  Future<List<AdminNotificationModel>> getNotifications() async {
    final snap = await _col.orderBy('date', descending: true).limit(50).get();
    return snap.docs
        .map((d) =>
            AdminNotificationModel.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  Future<int> getUnreadCount() async {
    final snap = await _col.where('is_read', isEqualTo: false).get();
    return snap.docs.length;
  }

  Future<void> createNotification(AdminNotificationModel notification) async {
    await _col.add(notification.toJson());
  }

  Future<void> markAsRead(String id) async {
    await _col.doc(id).update({'is_read': true});
  }

  Future<void> markAllAsRead() async {
    final snap = await _col.where('is_read', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'is_read': true});
    }
    await batch.commit();
  }

  Future<bool> hasNotificationForEmployeeMonth(
      String employeeId, String yearMonth) async {
    final startDate = '$yearMonth-01';
    final endDate = '$yearMonth-31';
    final snap = await _col
        .where('employee_id', isEqualTo: employeeId)
        .where('type', isEqualTo: 'early_leave_threshold')
        .where('date', isGreaterThanOrEqualTo: startDate)
        .where('date', isLessThanOrEqualTo: endDate)
        .limit(1)
        .get();
    return snap.docs.isNotEmpty;
  }
}
