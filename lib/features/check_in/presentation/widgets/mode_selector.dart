import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ModeSelector extends StatelessWidget {
  const ModeSelector({
    super.key,
    required this.currentMode,
    required this.onChanged,
  });

  final String currentMode;
  final ValueChanged<String> onChanged;

  static const _modes = [
    ('checkin', Icons.login, 'check_in', AppColors.gradientSuccess),
    ('checkout', Icons.logout, 'check_out', AppColors.gradientPrimary),
    ('absent', Icons.person_off, 'mark_absent', AppColors.gradientDanger),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _modes.map((m) {
        final active = currentMode == m.$1;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(m.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                gradient: active ? m.$4 : null,
                color: active
                    ? null
                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: active
                    ? null
                    : Border.all(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Icon(
                    m.$2,
                    size: 20,
                    color: active
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.$3.tr(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: active
                          ? Colors.white
                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
