import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/glass_card.dart';
import '../cubit/employee_management_cubit.dart';
import '../widgets/employee_form_sheet.dart';
import '../widgets/delete_confirm_dialog.dart';

class EmployeeManagementBody extends StatelessWidget {
  const EmployeeManagementBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EmployeeManagementCubit, EmployeeManagementState>(
      builder: (context, state) {
        final filtered = state.filtered;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(LangKeys.adminEmployeeMgmt.tr(),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('${state.employees.length} ${LangKeys.employees.tr()}',
                          style: TextStyle(fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                    ],
                  ),
                  _addButton(context),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                hint: LangKeys.adminSearchEmployee.tr(),
                prefixIcon: Icons.search,
                onChanged: (v) => context.read<EmployeeManagementCubit>().setSearch(v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading
                    ? _shimmer(context)
                    : filtered.isEmpty
                        ? Center(child: Text(LangKeys.noResults.tr(),
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final emp = filtered[i];
                              return Opacity(
                                opacity: emp.isActive ? 1.0 : 0.5,
                                child: GlassCard(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40, height: 40,
                                        decoration: BoxDecoration(
                                          gradient: AppColors.gradientPrimary,
                                          borderRadius: BorderRadius.circular(12)),
                                        child: Center(child: Text(
                                          emp.fullName.isNotEmpty ? emp.fullName[0].toUpperCase() : '?',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(children: [
                                              Flexible(child: Text(emp.fullName,
                                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                                                  overflow: TextOverflow.ellipsis)),
                                              if (emp.hasHousing) const Padding(padding: EdgeInsets.only(left: 4),
                                                  child: Icon(Icons.home, size: 12, color: AppColors.success)),
                                              if (emp.hasTravelPermission) const Padding(padding: EdgeInsets.only(left: 4),
                                                  child: Icon(Icons.flight, size: 12, color: AppColors.primary)),
                                            ]),
                                            Text('${emp.department} · ${emp.employeeId ?? ''}',
                                                style: TextStyle(fontSize: 11,
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(emp.isActive ? Icons.person : Icons.person_off,
                                            size: 18, color: emp.isActive ? AppColors.success : Colors.grey),
                                        onPressed: () => context.read<EmployeeManagementCubit>().toggleActive(emp),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit, size: 18, color: AppColors.primary),
                                        onPressed: () => showEmployeeFormSheet(context, employee: emp),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, size: 18, color: AppColors.danger),
                                        onPressed: () => showDeleteConfirmDialog(context, emp),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _addButton(BuildContext context) {
    return GestureDetector(
      onTap: () => showEmployeeFormSheet(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(gradient: AppColors.gradientPrimary, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.add, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(LangKeys.add.tr(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white)),
        ]),
      ),
    );
  }

  Widget _shimmer(BuildContext context) {
    return ListView.separated(
      itemCount: 5, separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, _) => Container(height: 64, decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16))),
    );
  }
}
