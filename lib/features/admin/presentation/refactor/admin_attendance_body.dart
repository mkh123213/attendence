import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/admin_attendance_cubit.dart';

class AdminAttendanceBody extends StatelessWidget {
  const AdminAttendanceBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsCubit>().state.isArabic;

    return BlocBuilder<AdminAttendanceCubit, AdminAttendanceState>(
      builder: (context, state) {
        return Column(
          children: [
            _buildHeader(context, state, isArabic),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AppTextField(
                hint: 'search_by_name_or_id'.tr(),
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
                      ? _buildMonthlyView(context, state, isArabic)
                      : _buildDailyView(context, state, isArabic),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(
      BuildContext context, AdminAttendanceState state, bool isArabic) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('admin_attendance_detail'.tr(),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              _buildViewToggle(context, state),
            ],
          ),
          const SizedBox(height: 12),
          _buildDatePicker(context, state, isArabic),
        ],
      ),
    );
  }

  Widget _buildViewToggle(BuildContext context, AdminAttendanceState state) {
    return Container(
      decoration: BoxDecoration(
        color:
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _toggleButton(
            context,
            'daily_view'.tr(),
            !state.isMonthlyView,
            () => context.read<AdminAttendanceCubit>().toggleView(),
          ),
          _toggleButton(
            context,
            'monthly_view'.tr(),
            state.isMonthlyView,
            () => context.read<AdminAttendanceCubit>().toggleView(),
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(
      BuildContext context, String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: active ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: active ? AppColors.gradientPrimary : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: active
                  ? Colors.white
                  : Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
            )),
      ),
    );
  }

  Widget _buildDatePicker(
      BuildContext context, AdminAttendanceState state, bool isArabic) {
    final cubit = context.read<AdminAttendanceCubit>();

    if (state.isMonthlyView) {
      final label =
          DateFormat('MMMM yyyy', isArabic ? 'ar' : 'en').format(state.selectedDate);
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              final prev = DateTime(
                  state.selectedDate.year, state.selectedDate.month - 1);
              cubit.loadMonth(prev);
            },
          ),
          GestureDetector(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: state.selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime(2030),
              );
              if (picked != null) cubit.loadMonth(picked);
            },
            child: Text(label,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              final next = DateTime(
                  state.selectedDate.year, state.selectedDate.month + 1);
              cubit.loadMonth(next);
            },
          ),
        ],
      );
    }

    final label = formatDateLocalized(state.dateStr, isArabic: isArabic);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () {
            final prev =
                state.selectedDate.subtract(const Duration(days: 1));
            cubit.loadDay(prev);
          },
        ),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: state.selectedDate,
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            );
            if (picked != null) cubit.loadDay(picked);
          },
          child: Text(label,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () {
            final next = state.selectedDate.add(const Duration(days: 1));
            cubit.loadDay(next);
          },
        ),
      ],
    );
  }

  Widget _buildDailyView(
      BuildContext context, AdminAttendanceState state, bool isArabic) {
    final rows = state.dailyRows;
    if (rows.isEmpty) {
      return Center(child: Text('no_records_today'.tr()));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final row = rows[index];
        final rec = row.record;
        final perm = row.permission;
        final status = parseStatus(rec?.status);
        final display = getStatusDisplay(status, isArabic: isArabic);

        return GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 48,
                decoration: BoxDecoration(
                  color: display.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.employee.fullName,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _timeChip(
                            context,
                            Icons.login,
                            rec?.checkInTime ?? '--:--',
                            AppColors.success),
                        const SizedBox(width: 8),
                        _timeChip(
                            context,
                            Icons.logout,
                            rec?.checkOutTime ?? '--:--',
                            AppColors.primary),
                        if (rec?.isEarlyLeave == true ||
                            rec?.status == 'early_leave') ...[
                          const SizedBox(width: 6),
                          Icon(Icons.warning_amber,
                              size: 14, color: AppColors.orange),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: display.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(display.label,
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: display.color)),
                  ),
                  if (perm != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        perm.permissionType.tr(),
                        style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: AppColors.purple),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _timeChip(
      BuildContext context, IconData icon, String time, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color.withValues(alpha: 0.7)),
        const SizedBox(width: 3),
        Text(time,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6))),
      ],
    );
  }

  Widget _buildMonthlyView(
      BuildContext context, AdminAttendanceState state, bool isArabic) {
    final summaries = state.filteredSummaries;
    if (summaries.isEmpty) {
      return Center(child: Text('no_records'.tr()));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: summaries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final s = summaries[index];
        return GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradientPrimary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        s.employee.fullName[0].toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.employee.fullName,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600)),
                        Text(s.employee.department,
                            style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _statBadge(context, 'present_days'.tr(),
                      '${s.presentDays}', AppColors.success),
                  const SizedBox(width: 6),
                  _statBadge(context, 'late_times'.tr(),
                      '${s.lateTimes}', AppColors.warning),
                  const SizedBox(width: 6),
                  _statBadge(context, 'early_leave'.tr(),
                      '${s.earlyLeaveTimes}', AppColors.orange),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _statBadge(context, 'absent'.tr(), '${s.absentDays}',
                      AppColors.danger),
                  const SizedBox(width: 6),
                  _statBadge(context, 'permissions_days'.tr(),
                      '${s.permissionDays}', AppColors.purple),
                  const SizedBox(width: 6),
                  _statBadge(context, 'total_late_hours'.tr(),
                      s.lateHoursFormatted, AppColors.primary),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _statBadge(
      BuildContext context, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(fontSize: 9, color: color),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
