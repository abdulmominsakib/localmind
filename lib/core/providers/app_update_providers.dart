import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/app_update_service.dart';
import 'storage_providers.dart';

final appUpdateClientProvider = Provider<AppUpdateClient>((ref) {
  return PlayAppUpdateClient();
});

final appUpdateServiceProvider = Provider<AppUpdateService>((ref) {
  return AppUpdateService(
    prefs: ref.watch(sharedPreferencesProvider),
    client: ref.watch(appUpdateClientProvider),
  );
});
