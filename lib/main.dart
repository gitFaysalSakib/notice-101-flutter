import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app/observers/app_provider_observer.dart';

void main() {
  runApp(
    const ProviderScope(
      observers: [AppProviderObserver()],
      child: NoticeBoardApp(),
    ),
  );
}
