import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/bs_customer_auth_provider.dart';
import '../../modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';
import 'bs_menu_item.dart';

class BsMenuService {
  const BsMenuService();

  List<BsMenuItem> getMenuItems({
    required bool isMerchant,
  }) {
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

    return <BsMenuItem>[
      const BsMenuItem(
        title: 'Dashboard',
        routePath: '/',
        icon: Icons.dashboard_outlined,
        permissionCode: 'DASHBOARD.VIEW',
      ),
      const BsMenuItem(
        title: 'Customer Dashboard',
        routePath: '/customer/dashboard',
        icon: Icons.people_alt_outlined,
      ),
      BsMenuItem(
        title: 'Settings',
        routePath: profileItem.routePath,
        icon: Icons.manage_accounts_outlined,
        permissionCode: 'SETTINGS.VIEW',
        children: <BsMenuItem>[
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