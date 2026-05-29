import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/service_locator.dart';
import '../../../attendance/data/repos/attendance_repo.dart';
import '../../../permissions/data/repos/permissions_repo.dart';
import '../cubit/admin_attendance_cubit.dart';
import '../refactor/admin_attendance_body.dart';

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminAttendanceCubit(
          getIt<AttendanceRepo>(), getIt<PermissionsRepo>())
        ..loadDay(),
      child: const AdminAttendanceBody(),
    );
  }
}
