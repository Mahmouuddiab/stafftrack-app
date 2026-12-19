import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/router/app_router.dart';
import 'package:staff_track/core/utils/jwt_utils.dart';

import 'auth_providers.dart';

/// The first route to open after the splash
final startupRouteProvider = FutureProvider.autoDispose<String>((ref) async {
  final local = ref.read(authLocalDsProvider);

  final token = await local.getToken();
  if (token == null || token.isEmpty) return AppRoutes.login;

  final info = decodeJwt(token);
  if (info == null || info.isExpired) {
    await local.clear();
    return AppRoutes.login;
  }

  return info.isAdmin ? AppRoutes.admin : AppRoutes.home;
});
