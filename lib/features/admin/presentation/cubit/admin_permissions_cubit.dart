import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../attendance/data/models/employee_model.dart';
import '../../../attendance/data/repos/attendance_repo.dart';
import '../../../permissions/data/models/permission_request_model.dart';
import '../../../permissions/data/repos/permissions_repo.dart';

class AdminPermissionsState {
  final List<PermissionRequestModel> permissions;
  final List<EmployeeModel> employees;
  final bool isLoading;
  final String filter;
  final bool showForm;
  final bool isSaving;
  final String? error;

  const AdminPermissionsState({
    this.permissions = const [],
    this.employees = const [],
    this.isLoading = true,
    this.filter = 'all',
    this.showForm = false,
    this.isSaving = false,
    this.error,
  });

  List<PermissionRequestModel> get filtered {
    if (filter == 'all') return permissions;
    return permissions.where((p) => p.status == filter).toList();
  }
}

class AdminPermissionsCubit extends Cubit<AdminPermissionsState> {
  final PermissionsRepo _repo;
  final AttendanceRepo _attendanceRepo;

  AdminPermissionsCubit(this._repo, this._attendanceRepo)
      : super(const AdminPermissionsState());

  Future<void> load() async {
    final results = await Future.wait([
      _repo.getAllPermissions(),
      _attendanceRepo.getEmployees(),
    ]);
    emit(AdminPermissionsState(
      permissions: results[0] as List<PermissionRequestModel>,
      employees: results[1] as List<EmployeeModel>,
      isLoading: false,
      filter: state.filter,
    ));
  }

  void setFilter(String value) => emit(AdminPermissionsState(
        permissions: state.permissions,
        employees: state.employees,
        isLoading: false,
        filter: value,
      ));

  void toggleForm(bool show) => emit(AdminPermissionsState(
        permissions: state.permissions,
        employees: state.employees,
        isLoading: false,
        filter: state.filter,
        showForm: show,
      ));

  Future<void> updateStatus(String id, String status) async {
    await _repo.updatePermissionStatus(id, status, 'Manager');
    await load();
  }

  Future<void> savePermission({
    required String employeeId,
    required String employeeName,
    required String permissionType,
    required String date,
    String? reason,
    String? approvedBy,
  }) async {
    if (permissionType == 'vacation') {
      final yearMonth = date.substring(0, 7);
      final count = await _repo.countMonthlyVacations(employeeId, yearMonth);
      if (count >= 2) {
        emit(AdminPermissionsState(
          permissions: state.permissions,
          employees: state.employees,
          isLoading: false,
          filter: state.filter,
          showForm: true,
          error: 'vacation_limit_reached',
        ));
        return;
      }
    }

    emit(AdminPermissionsState(
      permissions: state.permissions,
      employees: state.employees,
      isLoading: false,
      filter: state.filter,
      showForm: true,
      isSaving: true,
    ));

    final perm = await _repo.createPermission(PermissionRequestModel(
      id: '',
      employeeId: employeeId,
      employeeName: employeeName,
      permissionType: permissionType,
      date: date,
      reason: reason,
      approvedBy: approvedBy,
    ));

    emit(AdminPermissionsState(
      permissions: [perm, ...state.permissions],
      employees: state.employees,
      isLoading: false,
      filter: state.filter,
      showForm: false,
      isSaving: false,
    ));
  }
}
