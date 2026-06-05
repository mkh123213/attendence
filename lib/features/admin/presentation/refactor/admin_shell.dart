import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../cubit/admin_notifications_cubit.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key, required this.child});

  final Widget child;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  late final AdminNotificationsCubit _notifCubit;

  @override
  void initState() {
    super.initState();
    _notifCubit = getIt<AdminNotificationsCubit>()..loadUnreadCount();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsCubit>().state.isDark;

    return BlocProvider.value(
      value: _notifCubit,
      child: Scaffold(
        appBar: _buildAppBar(context, isDark),
        body: widget.child,
        bottomNavigationBar: _buildBottomNav(context, isDark),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isDark) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: isDark
          ? const Color(0xFF0F172A).withValues(alpha: 0.9)
          : Colors.white.withValues(alpha: 0.95),
      elevation: 0,
      title: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.gradientPrimary,
              borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.shield, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(LangKeys.appName.tr(),
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface)),
              Text(LangKeys.adminPanel.tr(),
                  style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
      actions: [
        BlocBuilder<AdminNotificationsCubit, AdminNotificationsState>(
          builder: (context, state) {
            return IconButton(
              onPressed: () => context.push('/admin/notifications'),
              icon: Badge(
                isLabelVisible: state.unreadCount > 0,
                label: Text('${state.unreadCount}',
                    style: const TextStyle(fontSize: 10)),
                backgroundColor: AppColors.orange,
                child: Icon(
                  Icons.notifications_outlined,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomNav(BuildContext context, bool isDark) {
    final location = GoRouterState.of(context).matchedLocation;
    final tabs = [
      ('/admin', Icons.dashboard, LangKeys.adminHome),
      ('/admin/employees', Icons.people, LangKeys.adminEmployees),
      ('/admin/permissions', Icons.description, LangKeys.permits),
      ('/admin/reports', Icons.bar_chart, LangKeys.adminReportsTab),
      ('/admin/settings', Icons.settings, LangKeys.settings),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF0F172A).withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        border: Border(top: BorderSide(
          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06))),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: tabs.map((tab) {
              final active = location == tab.$1;
              return GestureDetector(
                onTap: () => context.go(tab.$1),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        gradient: active ? AppColors.gradientPrimary : null,
                        borderRadius: BorderRadius.circular(12)),
                      child: Icon(tab.$2, size: 20,
                          color: active ? Colors.white
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                    ),
                    const SizedBox(height: 2),
                    Text(tab.$3.tr(),
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500,
                          color: active ? AppColors.primary
                            : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
