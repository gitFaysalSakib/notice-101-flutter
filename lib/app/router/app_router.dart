import 'package:flutter/material.dart';

import '../../features/notices/presentation/screens/notices_screen.dart';

abstract final class AppRoutes {
  static const String notices = '/';
}

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.notices:
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const NoticesScreen(),
        );
    }
  }
}
