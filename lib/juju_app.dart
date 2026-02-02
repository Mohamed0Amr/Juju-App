import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:juju/core/routing/app_router.dart';
import 'package:juju/core/theming/app_theme.dart';

class JujuApp extends StatelessWidget {
  const JujuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Juju',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          initialRoute: AppRouter.welcome,
          onGenerateRoute: AppRouter.generateRoute,
        );
      },
    );
  }
}
