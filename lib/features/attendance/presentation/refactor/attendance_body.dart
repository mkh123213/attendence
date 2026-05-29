import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/attendance_cubit.dart';
import '../cubit/attendance_state.dart';
import '../widgets/employee_card.dart';
import '../widgets/filter_tabs.dart';
import '../../../../core/widgets/app_text_field.dart';

class AttendanceBody extends StatelessWidget {
  const AttendanceBody({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsCubit>().state.isArabic;

    return BlocBuilder<AttendanceCubit, AttendanceState>(
      builder: (context, state) {
        final filtered = state.filtered;

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'attendance_list'.tr(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              AppTextField(
                hint: 'search_by_name_or_id'.tr(),
                prefixIcon: Icons.search,
                onChanged: (v) => context.read<AttendanceCubit>().setSearch(v),
              ),
              const SizedBox(height: 12),
              FilterTabs(
                activeFilter: state.activeFilter,
                onChanged: (v) => context.read<AttendanceCubit>().setFilter(v),
              ),
              const SizedBox(height: 8),
              Text(
                '${filtered.length} ${'employees'.tr()}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: state.isLoading
                    ? _buildShimmer(context)
                    : filtered.isEmpty
                        ? Center(
                            child: Text(
                              'no_results'.tr(),
                              style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            padding: const EdgeInsets.only(bottom: 16),
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, i) => EmployeeCard(
                              employee: filtered[i].employee,
                              record: filtered[i].record,
                              isArabic: isArabic,
                            ),
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShimmer(BuildContext context) {
    return ListView.separated(
      itemCount: 5,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, _) => Container(
        height: 80,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
