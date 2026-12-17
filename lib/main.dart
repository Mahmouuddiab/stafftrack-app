import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/network/api_constant.dart';
import 'package:staff_track/core/network/dio_helper.dart';
import 'package:staff_track/core/widgets/app_snackbar.dart';
import 'core/router/app_router.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  DioHelper.init(
    baseUrl: ApiConstant.baseUrl,
    enableLogger: true,
  );
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'StaffTrack',
      scaffoldMessengerKey: AppSnackBar.messengerKey,
      routerConfig: AppRouter.router,
    );
  }
}