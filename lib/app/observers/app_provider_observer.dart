import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Logs Riverpod provider lifecycle events in debug builds.
final class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void didAddProvider(ProviderObserverContext context, Object? value) {
    if (kDebugMode) {
      debugPrint(
        '[Riverpod] Added ${context.provider.name ?? context.provider.runtimeType}: $value',
      );
    }
  }

  @override
  void didUpdateProvider(
    ProviderObserverContext context,
    Object? previousValue,
    Object? newValue,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[Riverpod] Updated ${context.provider.name ?? context.provider.runtimeType}: '
        '$previousValue -> $newValue',
      );
    }
  }

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (kDebugMode) {
      debugPrint(
        '[Riverpod] Error in ${context.provider.name ?? context.provider.runtimeType}: $error',
      );
    }
  }

  @override
  void didUnmountProvider(ProviderObserverContext context) {
    if (kDebugMode) {
      debugPrint(
        '[Riverpod] Unmounted ${context.provider.name ?? context.provider.runtimeType}',
      );
    }
  }
}

