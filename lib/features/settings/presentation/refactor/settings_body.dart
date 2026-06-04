import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';
import '../widgets/settings_tile.dart';
import '../widgets/guard_profile_card.dart';

class SettingsBody extends StatelessWidget {
  const SettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final authState = getIt<AuthCubit>().state;
        final guardName = authState.displayName.isNotEmpty ? authState.displayName : 'guard'.tr();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'settings'.tr(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              GuardProfileCard(name: guardName),
              const SizedBox(height: 24),
              _buildSection(
                context,
                'appearance'.tr(),
                [
                  SettingsTile(
                    icon: state.isDark ? Icons.dark_mode : Icons.light_mode,
                    label: 'dark_mode'.tr(),
                    toggle: state.isDark,
                    onTap: () => context.read<SettingsCubit>().toggleDark(),
                  ),
                  SettingsTile(
                    icon: Icons.language,
                    label: 'arabic_rtl'.tr(),
                    toggle: state.isArabic,
                    onTap: () {
                      context.read<SettingsCubit>().toggleArabic();
                      final newLocale = state.isArabic
                          ? const Locale('en')
                          : const Locale('ar');
                      context.setLocale(newLocale);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                context,
                'notifications_settings'.tr(),
                [
                  SettingsTile(
                    icon: Icons.notifications,
                    label: 'late_arrival_alerts'.tr(),
                    toggle: true,
                    onTap: () {},
                  ),
                  SettingsTile(
                    icon: Icons.notifications,
                    label: 'missing_checkout_alerts'.tr(),
                    toggle: true,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSection(
                context,
                'account'.tr(),
                [
                  SettingsTile(
                    icon: Icons.person,
                    label: guardName,
                    subtitle: 'security_guard'.tr(),
                    hasArrow: true,
                    onTap: () {},
                  ),
                  SettingsTile(
                    icon: Icons.shield,
                    label: 'about_app'.tr(),
                    subtitle: 'SecureAttend v1.0',
                    hasArrow: true,
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildLogout(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Column(
            children: List.generate(items.length * 2 - 1, (i) {
              if (i.isOdd) {
                return Divider(
                  height: 1,
                  color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
                );
              }
              return items[i ~/ 2];
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildLogout(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        await getIt<AuthCubit>().signOut();
        if (context.mounted) context.go('/login');
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout, size: 16, color: AppColors.danger),
            ),
            const SizedBox(width: 12),
            Text(
              'sign_out'.tr(),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
