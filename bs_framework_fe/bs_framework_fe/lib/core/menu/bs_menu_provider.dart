import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/bs_portal_auth_provider.dart';
import 'bs_menu_item.dart';
import 'bs_menu_service.dart';

final bsMenuServiceProvider = Provider<BsMenuService>((ref) {
  return const BsMenuService();
});

final bsVisibleMenuItemsProvider =
    FutureProvider<List<BsMenuItem>>((ref) async {
  final me = await ref.watch(bsPortalMeProvider.future);

  final user = me['user'];

  if (user is! Map) {
    throw Exception('Invalid user data from server.');
  }

  final role = user['role']?.toString().toLowerCase() ?? '';

  if (role != 'customer' && role != 'merchant') {
    throw Exception('Invalid user role: $role');
  }

  final rawMenus = me['menus'];
  final rawPermissions = me['permissions'];

  if (rawMenus is! List || rawPermissions is! List) {
    throw Exception('Invalid menu or permission data.');
  }

  final permissions = rawPermissions
      .map((value) => value.toString().trim().toLowerCase())
      .toSet();

  return ref.watch(bsMenuServiceProvider).getMenuItems(
        rawMenus,
        role: role,
        permissions: permissions,
      );
});