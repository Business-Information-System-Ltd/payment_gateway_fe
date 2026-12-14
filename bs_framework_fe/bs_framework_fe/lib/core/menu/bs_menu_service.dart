import 'package:flutter/material.dart';

import 'bs_menu_item.dart';

class BsMenuService {
  const BsMenuService();

  List<BsMenuItem> getMenuItems({required bool isMerchant}) {
    final profileItem = isMerchant
        ? const BsMenuItem(
            title: 'Merchant Profile',
            routePath: '/merchant/profile',
            icon: Icons.storefront_outlined,
            permissionCode: 'SETTINGS.VIEW',
          )
        : const BsMenuItem(
            title: 'User Profile',
            routePath: '/settings/profile',
            icon: Icons.person_outline,
            permissionCode: 'SETTINGS.VIEW',
          );

    final dashboardItem = isMerchant
        ? const BsMenuItem(
            title: 'Merchant Dashboard',
            routePath: '/merchant/dashboard',
            icon: Icons.storefront_outlined,
            permissionCode: 'DASHBOARD.VIEW',
          )
        : const BsMenuItem(
            title: 'Customer Dashboard',
            routePath: '/customer/dashboard',
            icon: Icons.people_alt_outlined,
            permissionCode: 'DASHBOARD.VIEW',
          );

    return [
      dashboardItem,
      BsMenuItem(
        title: 'Settings',
        routePath: profileItem.routePath,
        icon: Icons.manage_accounts_outlined,
        permissionCode: 'SETTINGS.VIEW',
        children: [
          profileItem,
          const BsMenuItem(
            title: 'System Settings',
            routePath: '/settings/system',
            icon: Icons.tune_outlined,
            permissionCode: 'SETTINGS.VIEW',
          ),
        ],
      ),
    ];
  }
}