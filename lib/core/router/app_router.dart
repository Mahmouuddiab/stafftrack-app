import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/features/admin/domain/entities/admin_employee.dart';
import 'package:staff_track/features/admin/presentation/screens/add_employee_screen.dart';
import 'package:staff_track/features/admin/presentation/screens/admin_employees_screen.dart';
import 'package:staff_track/features/admin/presentation/screens/edit_employee_screen.dart';
import 'package:staff_track/features/attendence/presentation/screen/employee_home_screen.dart';
import 'package:staff_track/features/device/presentation/screens/register_device_screen.dart';
import '../../features/auth/presentation/screens/change_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';

abstract final class AppRoutes {
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String admin = '/admin';
  static const String registerDevice = '/register-device';
  static const String home = '/home';
  static const String addEmployee = '/admin/employees/add';
  static const String editEmployee = '/admin/employees/edit';
}

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (_, __) => const ChangePasswordScreen(),
      ),
      // Replace these with your real screens when you build them
      GoRoute(
        path: AppRoutes.admin,
        builder: (_, __) => const AdminEmployeesScreen(),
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
        path: AppRoutes.editEmployee,
        redirect: (_, state) =>
        state.extra is AdminEmployee ? null : AppRoutes.admin,
        builder: (_, state) =>
            EditEmployeeScreen(employee: state.extra! as AdminEmployee),
      ),
    ],
  );
}

class _Placeholder extends StatelessWidget {
  final String title;
  const _Placeholder(this.title);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Text('$title screen')),
  );
}
