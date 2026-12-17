/// Fallback connectivity check for platforms without `dart:io`.
Future<bool> hasInternetConnection() async => true;

