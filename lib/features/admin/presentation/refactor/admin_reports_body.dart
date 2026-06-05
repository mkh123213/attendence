import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../cubit/admin_reports_cubit.dart';

class AdminReportsBody extends StatelessWidget {
  const AdminReportsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminReportsCubit, AdminReportsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LangKeys.adminReports.tr(),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildLast7Days(context, state),
              const SizedBox(height: 16),
              if (state.deptStats.isNotEmpty) _buildDeptRates(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLast7Days(BuildContext context, AdminReportsState state) {
    final maxVal = state.last7Days.fold<int>(0, (m, d) => d.total > m ? d.total : m);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.bar_chart, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(LangKeys.adminLast7Days.tr(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: state.last7Days.map((day) {
                final h = maxVal > 0 ? (day.total / maxVal * 100) : 0.0;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('${day.total}', style: TextStyle(fontSize: 9,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                        const SizedBox(height: 4),
                        Container(
                          height: h.clamp(4, 100),
                          decoration: BoxDecoration(
                            gradient: AppColors.gradientPrimary,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
                        ),
                        const SizedBox(height: 4),
                        Text(day.date, style: TextStyle(fontSize: 9,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend(AppColors.success, LangKeys.present.tr()),
              const SizedBox(width: 16),
              _legend(AppColors.warning, LangKeys.late.tr()),
              const SizedBox(width: 16),
              _legend(AppColors.danger, LangKeys.absent.tr()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeptRates(BuildContext context, AdminReportsState state) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.trending_up, size: 16, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(LangKeys.adminDeptRates.tr(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 12),
          ...state.deptStats.map((d) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: Text(d.department, style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis)),
                    Text('${d.rate}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: d.rate / 100, minHeight: 8,
                    backgroundColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(
                      d.rate >= 80 ? AppColors.success : d.rate >= 60 ? AppColors.warning : AppColors.danger),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, color: color)),
      ],
    );
  }
}
