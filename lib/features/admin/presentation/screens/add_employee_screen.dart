import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/presentation/widgets/app_button.dart';
import '../../../auth/presentation/widgets/app_text_field.dart';
import '../../domain/entities/admin_employee.dart';
import '../providers/admin_providers.dart';

class AddEmployeeScreen extends ConsumerStatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  ConsumerState<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends ConsumerState<AddEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _number = TextEditingController();
  final _password = TextEditingController();
  String _role = 'Employee';

  @override
  void dispose() {
    _name.dispose();
    _number.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final password = _password.text;
    final employee = await ref
        .read(addEmployeeControllerProvider.notifier)
        .add(
      employeeNumber: _number.text.trim(),
      name: _name.text.trim(),
      password: password,
      role: _role,
    );
    if (employee == null || !mounted) return;

    await _showCredentials(employee, password);
    if (mounted) context.pop();
  }

  Future<void> _showCredentials(AdminEmployee employee, String password) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 56,
        ),
        title: const Text('Employee added'),
        content: SelectableText(
          'Name: ${employee.name}\n'
              'Employee number: ${employee.employeeNumber}\n'
              'Password: $password',
          style: const TextStyle(height: 1.8),
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: 'Employee number: ${employee.employeeNumber}\n'
                      'Password: $password',
                ),
              );
              AppSnackBar.success('Copied');
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(addEmployeeControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(addEmployeeControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add employee'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            AppTextField(
              controller: _name,
              label: 'Name',
              hint: 'Enter employee name',
              icon: Icons.person_outline_rounded,
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _number,
              label: 'Employee number',
              hint: 'For example: 1002',
              icon: Icons.badge_outlined,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Employee number is required'
                  : null,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _password,
              label: 'First password',
              hint: 'At least 8 characters',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) =>
              v == null || v.length < 8 ? 'At least 8 characters' : null,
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
            const SizedBox(height: 32),
            AppButton(
              text: 'Add employee',
              isLoading: loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
