import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/connectivity_checker.dart';

/// Shared application-wide providers (e.g., clock, asset bundle, connectivity).
final currentTimeProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
  name: 'currentTimeProvider',
);

/// Asset bundle provider used for loading bundled mock data and assets.
final assetBundleProvider = Provider<AssetBundle>(
  (ref) => rootBundle,
  name: 'assetBundleProvider',
);

/// Checks whether the device currently has an active internet connection.
final connectivityCheckProvider = Provider<Future<bool> Function()>(
  (ref) => hasInternetConnection,
  name: 'connectivityCheckProvider',
);
