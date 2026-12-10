import 'package:flutter/material.dart';

import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';

class BuckmeApp extends StatelessWidget {
  const BuckmeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BuckMe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.onGenerateRoute,
      navigatorObservers: [appRouteObserver],
      // The layout is designed in dp for phones; very large accessibility
      // text sizes are capped so cards keep the reference proportions.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2),
          ),
          child: child!,
        );
      },
    );
  }
}
