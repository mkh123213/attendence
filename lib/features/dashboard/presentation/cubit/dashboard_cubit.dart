import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../../attendance/data/repos/attendance_repo.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final AttendanceRepo _repo;

  DashboardCubit(this._repo) : super(const DashboardState());

  Future<void> load() async {
    final today = getTodayDate();
    final records = await _repo.getRecordsByDate(today);
    emit(state.copyWith(records: records, isLoading: false));
  }

  Future<void> refresh() async {
    emit(state.copyWith(isLoading: true));
    await load();
  }
}
