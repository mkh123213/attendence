import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../attendance/data/models/employee_model.dart';
import '../../../attendance/data/repos/attendance_repo.dart';

class EmployeeManagementState {
  final List<EmployeeModel> employees;
  final bool isLoading;
  final String search;

  const EmployeeManagementState({
    this.employees = const [],
    this.isLoading = true,
    this.search = '',
  });

  List<EmployeeModel> get filtered {
    if (search.isEmpty) return employees;
    final q = search.toLowerCase();
    return employees.where((e) =>
        e.fullName.toLowerCase().contains(q) ||
        (e.employeeId?.contains(q) ?? false) ||
        e.department.toLowerCase().contains(q)).toList();
  }

  EmployeeManagementState copyWith({
    List<EmployeeModel>? employees,
    bool? isLoading,
    String? search,
  }) =>
      EmployeeManagementState(
        employees: employees ?? this.employees,
        isLoading: isLoading ?? this.isLoading,
        search: search ?? this.search,
      );
}

class EmployeeManagementCubit extends Cubit<EmployeeManagementState> {
  final AttendanceRepo _repo;

  EmployeeManagementCubit(this._repo) : super(const EmployeeManagementState());

  Future<void> load() async {
    try {
      final employees = await _repo.getAllEmployees();
      emit(EmployeeManagementState(employees: employees, isLoading: false));
    } catch (e) {
      emit(const EmployeeManagementState(isLoading: false));
    }
  }

  void setSearch(String value) =>
      emit(state.copyWith(search: value));

  Future<void> saveEmployee(Map<String, dynamic> data, {String? editId}) async {
    try {
      if (editId != null) {
        await _repo.updateEmployee(editId, data);
      } else {
        await _repo.createEmployee(data);
      }
      await load();
    } catch (_) {
      await load();
    }
  }

  Future<void> deleteEmployee(String id) async {
    try {
      await _repo.deleteEmployee(id);
      await load();
    } catch (_) {
      await load();
    }
  }

  Future<void> toggleActive(EmployeeModel emp) async {
    try {
      await _repo.updateEmployee(emp.id, {'is_active': !emp.isActive});
      await load();
    } catch (_) {
      await load();
    }
  }
}
