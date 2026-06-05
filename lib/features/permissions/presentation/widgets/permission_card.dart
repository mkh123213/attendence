import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../data/models/permission_request_model.dart';

class PermissionCard extends StatelessWidget {
  const PermissionCard({super.key, required this.permission});

  final PermissionRequestModel permission;

  static const _typeConfig = {
    'travel_permission': (Icons.flight, Color(0xFFA855F7), 'travel_permission_type'),
    'housing_early_leave': (Icons.home, Color(0xFF22C55E), 'housing_early_leave'),
    'approved_early_departure': (Icons.access_time, Color(0xFFF59E0B), 'approved_early_departure'),
    'vacation': (Icons.calendar_today, Color(0xFF4F46E5), 'vacation'),
  };

  @override
  Widget build(BuildContext context) {
    final cfg = _typeConfig[permission.permissionType] ??
        (Icons.description, AppColors.primary, permission.permissionType);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: cfg.$2.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cfg.$2.withValues(alpha: 0.3)),
                ),
                child: Icon(cfg.$1, size: 20, color: cfg.$2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      permission.employeeName ?? '',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      cfg.$3.tr(),
                      style: TextStyle(fontSize: 12, color: cfg.$2),
                    ),
                  ],
                ),
              ),
              Text(
                permission.date,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
          if (permission.reason != null && permission.reason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              permission.reason!,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${LangKeys.by.tr()} ${permission.approvedBy ?? ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      LangKeys.approved.tr(),
                      style: const TextStyle(fontSize: 11, color: AppColors.success),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
