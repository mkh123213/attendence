import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../attendance/data/models/employee_model.dart';
import '../cubit/employee_management_cubit.dart';

void showEmployeeFormSheet(BuildContext context, {EmployeeModel? employee}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider.value(
      value: context.read<EmployeeManagementCubit>(),
      child: _EmployeeFormSheet(employee: employee),
    ),
  );
}

class _EmployeeFormSheet extends StatefulWidget {
  const _EmployeeFormSheet({this.employee});
  final EmployeeModel? employee;

  @override
  State<_EmployeeFormSheet> createState() => _EmployeeFormSheetState();
}

class _EmployeeFormSheetState extends State<_EmployeeFormSheet> {
  late final TextEditingController _idCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _posCtrl;
  late final TextEditingController _phoneCtrl;
  bool _hasHousing = false;
  bool _hasTravel = false;
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.employee;
    _idCtrl = TextEditingController(text: e?.employeeId ?? '');
    _nameCtrl = TextEditingController(text: e?.fullName ?? '');
    _deptCtrl = TextEditingController(text: e?.department ?? '');
    _posCtrl = TextEditingController(text: e?.position ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _hasHousing = e?.hasHousing ?? false;
    _hasTravel = e?.hasTravelPermission ?? false;
    _isActive = e?.isActive ?? true;
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _nameCtrl.dispose();
    _deptCtrl.dispose();
    _posCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _deptCtrl.text.isEmpty) return;
    setState(() => _saving = true);
    final data = {
      'employee_id': _idCtrl.text,
      'full_name': _nameCtrl.text,
      'department': _deptCtrl.text,
      'position': _posCtrl.text,
      'phone': _phoneCtrl.text,
      'has_housing': _hasHousing,
      'has_travel_permission': _hasTravel,
      'is_active': _isActive,
    };
    await context.read<EmployeeManagementCubit>().saveEmployee(
      data,
      editId: widget.employee?.id,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.employee != null ? LangKeys.adminEditEmployee.tr() : LangKeys.adminAddEmployee.tr(),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _label(LangKeys.adminEmployeeId.tr()),
            AppTextField(controller: _idCtrl, hint: 'EMP001'),
            const SizedBox(height: 10),
            _label(LangKeys.adminFullName.tr()),
            AppTextField(controller: _nameCtrl, hint: LangKeys.adminFullName.tr()),
            const SizedBox(height: 10),
            _label(LangKeys.adminDepartment.tr()),
            AppTextField(controller: _deptCtrl, hint: LangKeys.adminDepartment.tr()),
            const SizedBox(height: 10),
            _label(LangKeys.adminPosition.tr()),
            AppTextField(controller: _posCtrl, hint: LangKeys.adminPosition.tr()),
            const SizedBox(height: 10),
            _label(LangKeys.adminPhone.tr()),
            AppTextField(controller: _phoneCtrl, hint: '+966...', keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            _toggle(LangKeys.adminHasHousing.tr(), _hasHousing, (v) => setState(() => _hasHousing = v)),
            _toggle(LangKeys.adminHasTravel.tr(), _hasTravel, (v) => setState(() => _hasTravel = v)),
            _toggle(LangKeys.adminActiveEmployee.tr(), _isActive, (v) => setState(() => _isActive = v)),
            const SizedBox(height: 16),
            AppPrimaryButton(
              onPressed: _saving ? null : _save,
              label: LangKeys.adminSave.tr(),
              icon: Icons.check,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: TextStyle(fontSize: 12,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
      );

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44, height: 24,
              decoration: BoxDecoration(
                gradient: value ? AppColors.gradientPrimary : null,
                color: value ? null : Colors.grey.shade600,
                borderRadius: BorderRadius.circular(12),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(width: 20, height: 20,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
