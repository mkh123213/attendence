import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../../attendance/data/repos/attendance_repo.dart';

class AdminDashboardState {
  final int totalEmployees;
  final int present;
  final int absent;
  final int late;
  final int earlyLeave;
  final int totalRecords;
  final bool isLoading;

  const AdminDashboardState({
    this.totalEmployees = 0,
    this.present = 0,
    this.absent = 0,
    this.late = 0,
    this.earlyLeave = 0,
    this.totalRecords = 0,
    this.isLoading = true,
  });

  int get unregistered =>
      (totalEmployees - totalRecords).clamp(0, totalEmployees);
  int get attendanceRate =>
      totalEmployees > 0
          ? ((present + late + earlyLeave) * 100 ~/ totalEmployees)
          : 0;
}

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  final AttendanceRepo _repo;

  AdminDashboardCubit(this._repo) : super(const AdminDashboardState());

  Future<void> load() async {
    final today = getTodayDate();
    final results = await Future.wait([
      _repo.getRecordsByDate(today),
      _repo.getEmployees(),
    ]);
    final records = results[0] as dynamic;
    final employees = results[1] as dynamic;

    emit(AdminDashboardState(
      totalEmployees: employees.length,
      present: records.where((r) => r.status == 'present').length,
      absent: records.where((r) => r.status == 'absent').length,
      late: records.where((r) => r.status == 'late').length,
      earlyLeave: records
          .where((r) => r.isEarlyLeave || r.status == 'early_leave')
          .length,
      totalRecords: records.length,
      isLoading: false,
    ));
  }
}
