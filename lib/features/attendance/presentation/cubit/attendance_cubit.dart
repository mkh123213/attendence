import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../data/repos/attendance_repo.dart';
import 'attendance_state.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRepo _repo;

  AttendanceCubit(this._repo) : super(const AttendanceState());

  Future<void> load() async {
    final today = getTodayDate();
    final results = await Future.wait([
      _repo.getEmployees(),
      _repo.getRecordsByDate(today),
    ]);
    emit(state.copyWith(
      employees: results[0] as dynamic,
      records: results[1] as dynamic,
      isLoading: false,
    ));
  }

  void setSearch(String value) => emit(state.copyWith(search: value));

  void setFilter(String value) => emit(state.copyWith(activeFilter: value));
}
