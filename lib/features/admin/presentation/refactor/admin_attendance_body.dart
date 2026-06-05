import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/admin_attendance_cubit.dart';
import '../widgets/admin_view_toggle.dart';
import '../widgets/admin_date_picker.dart';
import '../widgets/admin_daily_view.dart';
import '../widgets/admin_monthly_view.dart';

class AdminAttendanceBody extends StatelessWidget {
  const AdminAttendanceBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsCubit>().state.isArabic;

    return BlocBuilder<AdminAttendanceCubit, AdminAttendanceState>(
      builder: (context, state) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(LangKeys.adminAttendanceDetail.tr(),
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const AdminViewToggle(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AdminDatePicker(isArabic: isArabic),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTextField(
                hint: LangKeys.searchByNameOrId.tr(),
                prefixIcon: Icons.search,
                onChanged: (v) =>
                    context.read<AdminAttendanceCubit>().setSearch(v),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.isMonthlyView
                      ? AdminMonthlyView(state: state)
                      : AdminDailyView(state: state),
            ),
          ],
        );
      },
    );
  }
}
