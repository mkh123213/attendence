import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../../attendance/data/models/attendance_record_model.dart';
import '../../../attendance/data/models/employee_model.dart';
import '../../../attendance/data/repos/attendance_repo.dart';
import '../../../permissions/data/models/permission_request_model.dart';
import '../../../permissions/data/repos/permissions_repo.dart';

class EmployeeMonthlySummary {
  final EmployeeModel employee;
  final int presentDays;
  final int lateTimes;
  final int earlyLeaveTimes;
  final int totalLateMinutes;
  final int absentDays;
  final int permissionDays;

  const EmployeeMonthlySummary({
    required this.employee,
    this.presentDays = 0,
    this.lateTimes = 0,
    this.earlyLeaveTimes = 0,
    this.totalLateMinutes = 0,
    this.absentDays = 0,
    this.permissionDays = 0,
  });

  String get lateHoursFormatted {
    final h = totalLateMinutes ~/ 60;
    final m = totalLateMinutes % 60;
    return '${h}h ${m}m';
  }
}

class AdminAttendanceState {
  final bool isMonthlyView;
  final DateTime selectedDate;
  final List<EmployeeModel> employees;
  final List<AttendanceRecordModel> records;
  final List<PermissionRequestModel> permissions;
  final List<EmployeeMonthlySummary> monthlySummaries;
  final bool isLoading;
  final String search;

  const AdminAttendanceState({
    this.isMonthlyView = false,
    required this.selectedDate,
    this.employees = const [],
    this.records = const [],
    this.permissions = const [],
    this.monthlySummaries = const [],
    this.isLoading = true,
    this.search = '',
  });

  String get dateStr => DateFormat('yyyy-MM-dd').format(selectedDate);
  String get monthStr => DateFormat('yyyy-MM').format(selectedDate);

  List<EmployeeDayRow> get dailyRows {
    final q = search.toLowerCase();
    return employees.where((e) {
      if (q.isEmpty) return true;
      return e.fullName.toLowerCase().contains(q) ||
          (e.employeeId?.toLowerCase().contains(q) ?? false);
    }).map((emp) {
      final rec = records.cast<AttendanceRecordModel?>().firstWhere(
            (r) => r!.employeeId == emp.id,
            orElse: () => null,
          );
      final perm = permissions.cast<PermissionRequestModel?>().firstWhere(
            (p) => p!.employeeId == emp.id,
            orElse: () => null,
          );
      return EmployeeDayRow(employee: emp, record: rec, permission: perm);
    }).toList();
  }

  List<EmployeeMonthlySummary> get filteredSummaries {
    if (search.isEmpty) return monthlySummaries;
    final q = search.toLowerCase();
    return monthlySummaries
        .where((s) =>
            s.employee.fullName.toLowerCase().contains(q) ||
            (s.employee.employeeId?.toLowerCase().contains(q) ?? false))
        .toList();
  }
}

class EmployeeDayRow {
  final EmployeeModel employee;
  final AttendanceRecordModel? record;
  final PermissionRequestModel? permission;
  const EmployeeDayRow(
      {required this.employee, this.record, this.permission});
}

class AdminAttendanceCubit extends Cubit<AdminAttendanceState> {
  final AttendanceRepo _repo;
  final PermissionsRepo _permissionsRepo;

  AdminAttendanceCubit(this._repo, this._permissionsRepo)
      : super(AdminAttendanceState(selectedDate: DateTime.now()));

  Future<void> loadDay([DateTime? date]) async {
    final d = date ?? state.selectedDate;
    emit(AdminAttendanceState(
      selectedDate: d,
      isMonthlyView: false,
      isLoading: true,
      search: state.search,
    ));

    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(d);
      final results = await Future.wait([
        _repo.getEmployees(),
        _repo.getRecordsByDate(dateStr),
        _permissionsRepo.getPermissionsByDate(dateStr),
      ]);

      emit(AdminAttendanceState(
        selectedDate: d,
        isMonthlyView: false,
        employees: results[0] as List<EmployeeModel>,
        records: results[1] as List<AttendanceRecordModel>,
        permissions: results[2] as List<PermissionRequestModel>,
        isLoading: false,
        search: state.search,
      ));
    } catch (e) {
      emit(AdminAttendanceState(
        selectedDate: d,
        isMonthlyView: false,
        isLoading: false,
        search: state.search,
      ));
    }
  }

  Future<void> loadMonth([DateTime? date]) async {
    final d = date ?? state.selectedDate;
    emit(AdminAttendanceState(
      selectedDate: d,
      isMonthlyView: true,
      isLoading: true,
      search: state.search,
    ));

    try {
      final startDate =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-01';
      final daysInMonth = DateTime(d.year, d.month + 1, 0).day;
      final endDate =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${daysInMonth.toString().padLeft(2, '0')}';

      final results = await Future.wait([
        _repo.getEmployees(),
        _repo.getRecordsByDateRange(startDate, endDate),
        _permissionsRepo.getPermissionsByDateRange(startDate, endDate),
      ]);

      final employees = results[0] as List<EmployeeModel>;
      final allRecords = results[1] as List<AttendanceRecordModel>;
      final allPermissions = results[2] as List<PermissionRequestModel>;

      final summaries = employees.map((emp) {
        final empRecords =
            allRecords.where((r) => r.employeeId == emp.id).toList();
        final empPerms =
            allPermissions.where((p) => p.employeeId == emp.id).toList();

        int lateTimes = 0;
        int earlyLeaveTimes = 0;
        int totalLateMinutes = 0;
        int absentDays = 0;
        int presentDays = 0;

        for (final r in empRecords) {
          if (r.status == 'absent') {
            absentDays++;
          } else if (r.status == 'present' || r.status == 'late') {
            presentDays++;
          }
          if (r.status == 'late' && r.checkInTime != null) {
            lateTimes++;
            final lateMins =
                timeToMinutes(r.checkInTime) - timeToMinutes(kWorkStart);
            if (lateMins > 0) totalLateMinutes += lateMins;
          }
          if (r.isEarlyLeave || r.status == 'early_leave') {
            earlyLeaveTimes++;
          }
        }

        return EmployeeMonthlySummary(
          employee: emp,
          presentDays: presentDays,
          lateTimes: lateTimes,
          earlyLeaveTimes: earlyLeaveTimes,
          totalLateMinutes: totalLateMinutes,
          absentDays: absentDays,
          permissionDays: empPerms.length,
        );
      }).toList();

      emit(AdminAttendanceState(
        selectedDate: d,
        isMonthlyView: true,
        employees: employees,
        records: allRecords,
        permissions: allPermissions,
        monthlySummaries: summaries,
        isLoading: false,
        search: state.search,
      ));
    } catch (e) {
      emit(AdminAttendanceState(
        selectedDate: d,
        isMonthlyView: true,
        isLoading: false,
        search: state.search,
      ));
    }
  }

  void setSearch(String value) {
    emit(AdminAttendanceState(
      selectedDate: state.selectedDate,
      isMonthlyView: state.isMonthlyView,
      employees: state.employees,
      records: state.records,
      permissions: state.permissions,
      monthlySummaries: state.monthlySummaries,
      isLoading: false,
      search: value,
    ));
  }

  void toggleView() {
    if (state.isMonthlyView) {
      loadDay();
    } else {
      loadMonth();
    }
  }
}
