import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/attendance_utils.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_state.dart';
import '../widgets/stat_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/recent_attendance_list.dart';

class DashboardBody extends StatefulWidget {
  const DashboardBody({super.key});

  @override
  State<DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<DashboardBody> {
  Timer? _timer;
  String _timeStr = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timer == null) {
      _updateTime();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    }
  }

  void _updateTime() {
    if (!mounted) return;
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    setState(() => _timeStr = '$h:$m:$s');
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<SettingsCubit>().state.isArabic;

    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) {
        return RefreshIndicator(
          onRefresh: () async => context.read<DashboardCubit>().refresh(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHero(state, isArabic),
                const SizedBox(height: 24),
                Text('todays_summary'.tr(),
                    style: _sectionStyle(context)),
                const SizedBox(height: 12),
                _buildStats(state),
                const SizedBox(height: 24),
                Text('quick_actions'.tr(),
                    style: _sectionStyle(context)),
                const SizedBox(height: 12),
                const QuickActions(),
                const SizedBox(height: 24),
                Text('recent_entries'.tr(),
                    style: _sectionStyle(context)),
                const SizedBox(height: 12),
                RecentAttendanceList(
                  records: state.records.reversed.take(5).toList(),
                  isLoading: state.isLoading,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHero(DashboardState state, bool isArabic) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.gradientHero,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatDateLocalized(getTodayDate(), isArabic: isArabic),
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            _timeStr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${'total_records_today'.tr()}: ${state.records.length}',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(DashboardState state) {
    if (state.isLoading) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
        children: List.generate(4, (_) => _shimmer()),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: [
        StatCard(label: 'present'.tr(), value: state.present, icon: Icons.person, gradient: AppColors.gradientSuccess),
        StatCard(label: 'late'.tr(), value: state.late, icon: Icons.access_time, gradient: AppColors.gradientWarning),
        StatCard(label: 'absent'.tr(), value: state.absent, icon: Icons.person_off, gradient: AppColors.gradientDanger),
        StatCard(label: 'early_leave'.tr(), value: state.earlyLeave, icon: Icons.warning_amber, gradient: AppColors.gradientPrimary),
      ],
    );
  }

  Widget _shimmer() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  TextStyle _sectionStyle(BuildContext context) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      );
}
