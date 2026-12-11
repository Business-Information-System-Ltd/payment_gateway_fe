import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/bs_permission_provider.dart';
import '../../modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';
import 'bs_menu_item.dart';
import 'bs_menu_service.dart';

final bsMenuServiceProvider = Provider<BsMenuService>((ref) {
  return const BsMenuService();
});

final bsMenuItemsProvider = Provider<List<BsMenuItem>>((ref) {
  final merchant = ref.watch(merchantProfileProvider);

  return ref.watch(bsMenuServiceProvider).getMenuItems(
        isMerchant: merchant != null,
      );
});

final bsVisibleMenuItemsProvider = Provider<List<BsMenuItem>>((ref) {
  final permissionService = ref.watch(bsPermissionServiceProvider);
  final items = ref.watch(bsMenuItemsProvider);

  BsMenuItem? filterItem(BsMenuItem item) {
    final visibleChildren = item.children
        .map(filterItem)
        .whereType<BsMenuItem>()
        .toList();

    final allowed = permissionService.hasPermission(item.permissionCode);

    if (!allowed && visibleChildren.isEmpty) {
      return null;
    }

    return BsMenuItem(
      title: item.title,
      routePath: visibleChildren.isNotEmpty
          ? visibleChildren.first.routePath
          : item.routePath,
      icon: item.icon,
      moduleCode: item.moduleCode,
      permissionCode: item.permissionCode,
      children: visibleChildren,
    );
  }

  return items.map(filterItem).whereType<BsMenuItem>().toList();
});