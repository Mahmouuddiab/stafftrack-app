import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/widgets/app_snackbar.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../providers/auth_providers.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final ok = await ref
        .read(changePasswordControllerProvider.notifier)
        .submit(_current.text, _new.text);
    if (!mounted || !ok) return;

    AppSnackBar.success('Password changed. Please sign in again.');
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(changePasswordControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(changePasswordControllerProvider).isLoading;

    return AuthLayout(
      icon: Icons.lock_reset_rounded,
      title: 'Change password',
      subtitle: 'Create a new password to secure your account',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              controller: _current,
              label: 'Current password',
              hint: 'Enter current password',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              validator: (v) => v == null || v.isEmpty
                  ? 'Current password is required'
                  : null,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _new,
              label: 'New password',
              hint: 'At least 8 characters',
              icon: Icons.key_outlined,
              isPassword: true,
              validator: (v) {
                if (v == null || v.length < 8) return 'At least 8 characters';
                if (v == _current.text) return 'Choose a different password';
                return null;
              },
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _confirm,
              label: 'Confirm password',
              hint: 'Re-enter new password',
              icon: Icons.verified_user_outlined,
              isPassword: true,
              textInputAction: TextInputAction.done,
              onSubmitted: loading ? null : _submit,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Confirm your password';
                if (v != _new.text) return 'Passwords do not match';
                return null;
              },
            ),
            const SizedBox(height: 32),
            AppButton(
              text: 'Update password',
              isLoading: loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}