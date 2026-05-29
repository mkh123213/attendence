import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../attendance/data/repos/attendance_repo.dart';
import 'attendance_detail_state.dart';

class AttendanceDetailCubit extends Cubit<AttendanceDetailState> {
  final AttendanceRepo _repo;

  AttendanceDetailCubit(this._repo) : super(const AttendanceDetailState());

  Future<void> load(String employeeId) async {
    final results = await Future.wait([
      _repo.getEmployeeById(employeeId),
      _repo.getRecordsByEmployee(employeeId),
    ]);
    emit(state.copyWith(
      employee: results[0] as dynamic,
      records: results[1] as dynamic,
      isLoading: false,
    ));
  }
}
