import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../auth/presentation/widgets/app_button.dart';
import '../../../auth/presentation/widgets/auth_layout.dart';
import '../providers/device_providers.dart';
import '../widgets/device_info_tile.dart';

class RegisterDeviceScreen extends ConsumerWidget {
  const RegisterDeviceScreen({super.key});

  Future<void> _register(BuildContext context, WidgetRef ref) async {
    final ok =
    await ref.read(registerDeviceControllerProvider.notifier).register();
    if (!ok || !context.mounted) return;

    AppSnackBar.success('Phone registered successfully');
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(registerDeviceControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(registerDeviceControllerProvider).isLoading;

    return AuthLayout(
      icon: Icons.phonelink_lock_rounded,
      title: 'Register your phone',
      subtitle: 'Link this phone to your account to record attendance',
      child: Column(
        children: [
          const DeviceInfoTile(
            icon: Icons.fingerprint_rounded,
            title: 'Secured by biometrics',
            subtitle: 'Only you can check in and out',
          ),
          const SizedBox(height: 12),
          const DeviceInfoTile(
            icon: Icons.smartphone_rounded,
            title: 'One phone per attendence',
            subtitle: 'To change your phone, contact the admin',
          ),
          const SizedBox(height: 12),
          const DeviceInfoTile(
            icon: Icons.shield_outlined,
            title: 'Your privacy is protected',
            subtitle: 'Your fingerprint never leaves this phone',
          ),
          const SizedBox(height: 32),
          AppButton(
            text: 'Register this phone',
            isLoading: loading,
            onPressed: () => _register(context, ref),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: loading ? null : () => context.go(AppRoutes.login),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            child: const Text('Back to sign in'),
          ),
        ],
      ),
    );
  }
}
