import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/admin_employee.dart';
import '../providers/admin_providers.dart';

class ResetEmployeeButton extends ConsumerWidget {
  final AdminEmployee employee;
  const ResetEmployeeButton({super.key, required this.employee});

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<String>(
      context: context,
      builder: (_) => _ConfirmResetDialog(employee: employee),
    );
    // null = canceled, empty = random password
    if (input == null || !context.mounted) return;

    final password = await ref
        .read(resetEmployeeControllerProvider.notifier)
        .reset(id: employee.id, newPassword: input.isEmpty ? null : input);
    if (password == null || !context.mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 56,
        ),
        title: const Text('Reset done'),
        content: SelectableText(
          'Give these to the employee. The password is shown only once.\n\n'
              'Employee number: ${employee.employeeNumber}\n'
              'Temporary password: $password',
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: 'Employee number: ${employee.employeeNumber}\n'
                      'Temporary password: $password',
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
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(resetEmployeeControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(resetEmployeeControllerProvider).isLoading;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton.icon(
        onPressed: loading ? null : () => _reset(context, ref),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.red,
          side: const BorderSide(color: AppColors.red),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: loading
            ? const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.red,
          ),
        )
            : const Icon(Icons.lock_reset_rounded),
        label: const Text('Reset password & phone'),
      ),
    );
  }
}

class _ConfirmResetDialog extends StatefulWidget {
  final AdminEmployee employee;
  const _ConfirmResetDialog({required this.employee});

  @override
  State<_ConfirmResetDialog> createState() => _ConfirmResetDialogState();
}

class _ConfirmResetDialogState extends State<_ConfirmResetDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset password & phone?'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'This changes the password of ${widget.employee.name} and '
                  'removes their registered phone.'
                  '${widget.employee.isAdmin ? '\n\nThis is an ADMIN account.' : ''}',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(
                labelText: 'Temporary password (optional)',
                helperText: 'Leave empty for a random one',
                border: OutlineInputBorder(),
              ),
              validator: (v) => v != null && v.isNotEmpty && v.length < 8
                  ? 'At least 8 characters'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_password.text);
            }
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.red),
          child: const Text('Reset'),
        ),
      ],
    );
  }
}
