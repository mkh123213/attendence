import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/admin_notification_model.dart';
import '../../data/repos/admin_notifications_repo.dart';

class AdminNotificationsState {
  final List<AdminNotificationModel> notifications;
  final int unreadCount;
  final bool isLoading;

  const AdminNotificationsState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = true,
  });
}

class AdminNotificationsCubit extends Cubit<AdminNotificationsState> {
  final AdminNotificationsRepo _repo;

  AdminNotificationsCubit(this._repo)
      : super(const AdminNotificationsState());

  Future<void> load() async {
    final results = await Future.wait([
      _repo.getNotifications(),
      _repo.getUnreadCount(),
    ]);
    emit(AdminNotificationsState(
      notifications: results[0] as List<AdminNotificationModel>,
      unreadCount: results[1] as int,
      isLoading: false,
    ));
  }

  Future<void> loadUnreadCount() async {
    final count = await _repo.getUnreadCount();
    emit(AdminNotificationsState(
      notifications: state.notifications,
      unreadCount: count,
      isLoading: state.isLoading,
    ));
  }

  Future<void> markAsRead(String id) async {
    await _repo.markAsRead(id);
    await load();
  }

  Future<void> markAllAsRead() async {
    await _repo.markAllAsRead();
    await load();
  }
}
