import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/core/widgets/app_snackbar.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../providers/auth_providers.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_layout.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final session = await ref
        .read(loginControllerProvider.notifier)
        .login(_number.text.trim(), _password.text);
    if (!mounted || session == null) return;

    if (session.mustChangePassword) {
      context.go(AppRoutes.changePassword);
    } else if (session.employee.isAdmin) {
      context.go(AppRoutes.admin);
    } else if (!session.deviceRegistered) {
      context.go(AppRoutes.registerDevice);
    } else {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _openChangePassword() async {
    if (!_formKey.currentState!.validate()) {
      AppSnackBar.info('Enter your attendence number and current password first');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    final session = await ref
        .read(loginControllerProvider.notifier)
        .login(_number.text.trim(), _password.text);
    if (!mounted || session == null) return;

    context.push(AppRoutes.changePassword);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(loginControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(loginControllerProvider).isLoading;

    return AuthLayout(
      icon: Icons.fingerprint_rounded,
      title: 'Welcome back',
      subtitle: 'Sign in to record your attendance',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              controller: _number,
              label: 'Employee number',
              hint: 'Enter your attendence number',
              icon: Icons.badge_outlined,
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Employee number is required'
                  : null,
            ),
            const SizedBox(height: 20),
            AppTextField(
              controller: _password,
              label: 'Password',
              hint: 'Enter your password',
              icon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              onSubmitted: loading ? null : _submit,
              validator: (v) =>
              v == null || v.isEmpty ? 'Password is required' : null,
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: loading ? null : _openChangePassword,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                ),
                child: const Text(
                  'Change password?',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'Sign in',
              isLoading: loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}