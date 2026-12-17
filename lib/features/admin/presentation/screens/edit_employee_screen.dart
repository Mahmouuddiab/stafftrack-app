import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/features/admin/presentation/widgets/reset_employee_button.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/presentation/widgets/app_button.dart';
import '../../../auth/presentation/widgets/app_text_field.dart';
import '../../domain/entities/admin_employee.dart';
import '../providers/admin_providers.dart';

class EditEmployeeScreen extends ConsumerStatefulWidget {
  final AdminEmployee employee;
  const EditEmployeeScreen({super.key, required this.employee});

  @override
  ConsumerState<EditEmployeeScreen> createState() => _EditEmployeeScreenState();
}

class _EditEmployeeScreenState extends ConsumerState<EditEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.employee.name);
  late String _role = widget.employee.isAdmin ? 'Admin' : 'Employee';
  late bool _isActive = widget.employee.isActive;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<bool> _confirmDeactivate() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deactivate employee?'),
        content: Text('${widget.employee.name} will be marked as inactive.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.red),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    if (widget.employee.isActive && !_isActive) {
      if (!await _confirmDeactivate() || !mounted) return;
    }

    final ok = await ref
        .read(updateEmployeeControllerProvider.notifier)
        .save(
          id: widget.employee.id,
          name: _name.text.trim(),
          isActive: _isActive,
          role: _role,
        );
    if (!ok || !mounted) return;

    AppSnackBar.success('Employee updated');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(updateEmployeeControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(updateEmployeeControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit employee'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Employee number: ${widget.employee.employeeNumber}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _name,
              label: 'Name',
              hint: 'Enter employee name',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),
            const Text(
              'Role',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Employee',
                  label: Text('Employee'),
                  icon: Icon(Icons.person_outline_rounded),
                ),
                ButtonSegment(
                  value: 'Admin',
                  label: Text('Admin'),
                  icon: Icon(Icons.admin_panel_settings_outlined),
                ),
              ],
              selected: {_role},
              showSelectedIcon: false,
              onSelectionChanged: loading
                  ? null
                  : (value) => setState(() => _role = value.first),
              style: SegmentedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            const SizedBox(height: 20),
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                value: _isActive,
                onChanged: loading
                    ? null
                    : (value) => setState(() => _isActive = value),
                activeTrackColor: AppColors.success,
                title: const Text('Active account'),
                subtitle: Text(_isActive ? 'Active' : 'Inactive'),
              ),
            ),
            const SizedBox(height: 32),
            AppButton(
              text: 'Save changes',
              isLoading: loading,
              onPressed: _save,
            ),
            const SizedBox(height: 12),
            ResetEmployeeButton(employee: widget.employee),
          ],
        ),
      ),
    );
  }
}
