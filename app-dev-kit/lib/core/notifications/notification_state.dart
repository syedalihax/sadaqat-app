import 'package:flutter/foundation.dart';

final unreadNotifications = ValueNotifier<bool>(false);

void markNotificationUnread() {
  unreadNotifications.value = true;
}

void clearUnreadNotifications() {
  unreadNotifications.value = false;
}
