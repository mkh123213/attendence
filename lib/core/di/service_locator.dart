import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/admin/data/data_source/admin_notifications_data_source.dart';
import '../../features/admin/data/repos/admin_notifications_repo.dart';
import '../../features/admin/presentation/cubit/admin_notifications_cubit.dart';
import '../../features/auth/data/data_source/auth_firebase_data_source.dart';
import '../../features/auth/data/repos/auth_repo.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/attendance/data/data_source/attendance_firestore_data_source.dart';
import '../../features/attendance/data/repos/attendance_repo.dart';
import '../../features/attendance/presentation/cubit/attendance_cubit.dart';
import '../../features/check_in/presentation/cubit/check_in_cubit.dart';
import '../../features/attendance_detail/presentation/cubit/attendance_detail_cubit.dart';
import '../../features/dashboard/presentation/cubit/dashboard_cubit.dart';
import '../../features/permissions/data/data_source/permissions_local_data_source.dart';
import '../../features/permissions/data/repos/permissions_repo.dart';
import '../../features/permissions/presentation/cubit/permissions_cubit.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../../features/settings/data/data_source/settings_local_data_source.dart';
import '../../features/settings/data/repos/settings_repo.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final prefs = await SharedPreferences.getInstance();
  final firestore = FirebaseFirestore.instance;
  final firebaseAuth = FirebaseAuth.instance;

  // Data sources
  getIt.registerLazySingleton(() => AuthFirebaseDataSource(firebaseAuth, firestore));
  getIt.registerLazySingleton(() => AttendanceFirestoreDataSource(firestore));
  getIt.registerLazySingleton(() => PermissionsFirestoreDataSource(firestore));
  getIt.registerLazySingleton(() => AdminNotificationsDataSource(firestore));
  getIt.registerLazySingleton(() => SettingsLocalDataSource(prefs));

  // Repos
  getIt.registerLazySingleton(() => AuthRepo(getIt<AuthFirebaseDataSource>()));
  getIt.registerLazySingleton(() => AttendanceRepo(getIt<AttendanceFirestoreDataSource>()));
  getIt.registerLazySingleton(() => PermissionsRepo(getIt<PermissionsFirestoreDataSource>()));
  getIt.registerLazySingleton(() => AdminNotificationsRepo(getIt<AdminNotificationsDataSource>()));
  getIt.registerLazySingleton(() => SettingsRepo(getIt<SettingsLocalDataSource>()));

  // Cubits
  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepo>()));
  getIt.registerLazySingleton(() => SettingsCubit(getIt<SettingsRepo>()));
  getIt.registerLazySingleton(() => AdminNotificationsCubit(getIt<AdminNotificationsRepo>()));
  getIt.registerFactory(() => DashboardCubit(getIt<AttendanceRepo>()));
  getIt.registerFactory(() => AttendanceCubit(getIt<AttendanceRepo>()));
  getIt.registerFactory(() => CheckInCubit(
        getIt<AttendanceRepo>(),
        getIt<PermissionsRepo>(),
        getIt<AdminNotificationsRepo>(),
      ));
  getIt.registerFactory(() => AttendanceDetailCubit(getIt<AttendanceRepo>()));
  getIt.registerFactory(() => PermissionsCubit(getIt<PermissionsRepo>(), getIt<AttendanceRepo>()));
  getIt.registerFactory(() => NotificationsCubit(getIt<AttendanceRepo>(), getIt<SettingsRepo>()));
}
