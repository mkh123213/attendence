import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../permissions/presentation/widgets/add_permission_sheet.dart';
import '../cubit/admin_permissions_cubit.dart';

class AdminPermissionsBody extends StatelessWidget {
  const AdminPermissionsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminPermissionsCubit, AdminPermissionsState>(
      listener: (context, state) {
        if (state.error == 'vacation_limit_reached') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('vacation_limit_error'.tr()),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      },
      builder: (context, state) {
        final filtered = state.filtered;
        return Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('admin_permissions_mgmt'.tr(),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      _buildAddButton(context),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFilterTabs(context, state.filter),
                  const SizedBox(height: 12),
                  Expanded(
                    child: state.isLoading
                        ? _shimmer(context)
                        : filtered.isEmpty
                            ? Center(
                                child: Text('no_permissions'.tr(),
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.5))))
                            : ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, i) {
                                  final p = filtered[i];
                                  return GlassCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(p.employeeName ?? '',
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.w600)),
                                                  Text(p.permissionType.tr(),
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors
                                                              .primary)),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(p.date,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface
                                                            .withValues(
                                                                alpha: 0.5))),
                                                _statusLabel(p.status),
                                              ],
                                            ),
                                          ],
                                        ),
                                        if (p.reason != null &&
                                            p.reason!.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.04),
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                            child: Text(p.reason!,
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withValues(
                                                            alpha: 0.6))),
                                          ),
                                        ],
                                        if (p.status == 'pending') ...[
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: _actionButton(
                                                  context,
                                                  'admin_approve'.tr(),
                                                  Icons.check_circle,
                                                  AppColors.gradientSuccess,
                                                  () => context
                                                      .read<
                                                          AdminPermissionsCubit>()
                                                      .updateStatus(
                                                          p.id, 'approved'),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: _actionButton(
                                                  context,
                                                  'admin_reject'.tr(),
                                                  Icons.cancel,
                                                  AppColors.gradientDanger,
                                                  () => context
                                                      .read<
                                                          AdminPermissionsCubit>()
                                                      .updateStatus(
                                                          p.id, 'rejected'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
            ),
            if (state.showForm)
              AddPermissionSheet(
                employees: state.employees,
                isSaving: state.isSaving,
                onClose: () =>
                    context.read<AdminPermissionsCubit>().toggleForm(false),
                onSave: ({
                  required employeeId,
                  required employeeName,
                  required permissionType,
                  required date,
                  reason,
                  approvedBy,
                }) =>
                    context.read<AdminPermissionsCubit>().savePermission(
                          employeeId: employeeId,
                          employeeName: employeeName,
                          permissionType: permissionType,
                          date: date,
                          reason: reason,
                          approvedBy: approvedBy,
                        ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<AdminPermissionsCubit>().toggleForm(true),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppColors.gradientPrimary,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text('add'.tr(),
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context, String active) {
    const filters = ['all', 'pending', 'approved', 'rejected'];
    final labels = {
      'all': 'all'.tr(),
      'pending': 'pending'.tr(),
      'approved': 'approved'.tr(),
      'rejected': 'admin_rejected'.tr(),
    };
    return Row(
      children: filters
          .map((f) => Expanded(
                child: GestureDetector(
                  onTap: () =>
                      context.read<AdminPermissionsCubit>().setFilter(f),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                        gradient:
                            active == f ? AppColors.gradientPrimary : null,
                        color: active == f
                            ? null
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12)),
                    child: Text(labels[f] ?? f,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: active == f
                                ? Colors.white
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.6))),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _statusLabel(String status) {
    final color = switch (status) {
      'approved' => AppColors.success,
      'rejected' => AppColors.danger,
      _ => AppColors.warning,
    };
    return Text(status.tr(),
        style:
            TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color));
  }

  Widget _actionButton(BuildContext context, String label, IconData icon,
      Gradient gradient, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
            gradient: gradient, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _shimmer(BuildContext context) {
    return ListView.separated(
      itemCount: 4,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, _) => Container(
          height: 80,
          decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(16))),
    );
  }
}
