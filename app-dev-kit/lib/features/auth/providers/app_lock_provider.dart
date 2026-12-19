import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_lock_service.dart';

final appLockServiceProvider = Provider<AppLockService>(
  (ref) => AppLockService(),
);
