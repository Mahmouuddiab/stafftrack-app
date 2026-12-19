import 'package:go_router/go_router.dart';
import 'package:staff_track/core/screens/splash_screen.dart';
import 'package:staff_track/features/attendence/presentation/screen/employee_history_screen.dart';
import '../../features/admin/domain/entities/admin_employee.dart';
import '../../features/admin/presentation/screens/add_employee_screen.dart';
import '../../features/admin/presentation/screens/admin_shell_screen.dart';
import '../../features/admin/presentation/screens/edit_employee_screen.dart';
import '../../features/attendence/presentation/screen/employee_home_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/device/presentation/screens/register_device_screen.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String admin = '/admin';
  static const String registerDevice = '/register-device';
  static const String home = '/home';
  static const String addEmployee = '/admin/employees/add';
  static const String editEmployee = '/admin/employees/edit';
  static const String history = '/history';
}

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, __) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (_, __) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) => const AdminShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.registerDevice,
        builder: (_, __) => const RegisterDeviceScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const EmployeeHomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.addEmployee,
        builder: (_, __) => const AddEmployeeScreen(),
      ),
      GoRoute(
        path: AppRoutes.history,
        builder: (_, __) => const EmployeeHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.editEmployee,
        redirect: (_, state) =>
            state.extra is AdminEmployee ? null : AppRoutes.admin,
        builder: (_, state) =>
            EditEmployeeScreen(employee: state.extra! as AdminEmployee),
      ),
    ],
  );
}
