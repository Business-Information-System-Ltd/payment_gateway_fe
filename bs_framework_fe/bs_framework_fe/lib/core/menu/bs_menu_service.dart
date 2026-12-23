import 'package:flutter/material.dart';

import 'bs_menu_item.dart';

class BsMenuService {
  const BsMenuService();

  List<BsMenuItem> getMenuItems(
    List<dynamic> menuData, {
    required String role,
    required Set<String> permissions,
  }) {
    final normalizedRole = role.toLowerCase();
    final result = <BsMenuItem>[];

    for (final menu in menuData) {
      if (menu is! Map) continue;

      final key = menu['key']?.toString().toLowerCase() ?? '';
      final permission = menu['permission']?.toString().toLowerCase() ?? '';

      if (permission.isEmpty || !permissions.contains(permission)) {
        continue;
      }

      switch (key) {
        case 'dashboard':
          if (normalizedRole == 'merchant') {
            result.add(
              const BsMenuItem(
                title: 'Dashboard',
                routePath: '/merchant/dashboard',
                icon: Icons.dashboard_outlined,
                permissionCode: 'dashboard.view',
              ),
            );
          } else if (normalizedRole == 'customer') {
            result.add(
              const BsMenuItem(
                title: 'Dashboard',
                routePath: '/customer/product',
                icon: Icons.dashboard_outlined,
                permissionCode: 'dashboard.view',
              ),
            );
          }
          break;

        case 'customer_dashboard':
          if (normalizedRole == 'customer') {
            result.add(
              const BsMenuItem(
                title: 'Product List',
                routePath: '/customer/dashboard',
                icon: Icons.people_alt_outlined,
                permissionCode: 'customer_dashboard.view',
              ),
            );
          }
          break;

        case 'customer_order':
          if (normalizedRole == 'merchant') {
            result.add(
              const BsMenuItem(
                title: 'Customer Order',
                routePath: '/merchant/customer-orders',
                icon: Icons.shopping_cart_outlined,
                permissionCode: 'customer_order.view',
              ),
            );
          }
          break;
        case 'product_list':
          if (normalizedRole == 'customer') {
            result.add(
              const BsMenuItem(
                title: 'Product List',
                routePath: '/customer/product',
                icon: Icons.shopping_cart_outlined,
                permissionCode: 'product_list.view',
              ),
            );
          }
          break;

          case 'add_to_cart':
          if (normalizedRole == 'customer') {
            result.add(
              const BsMenuItem(
                title: 'Add to Cart',
                routePath: '/customer/cart',
                icon: Icons.shopping_cart_outlined,
                permissionCode: 'add_to_cart.view',
              ),
            );
          }
        case 'settlement':
          if (normalizedRole == 'merchant') {
            result.add(
              const BsMenuItem(
                title: 'Settlement',
                routePath: '/merchant/settlement',
                icon: Icons.account_balance_wallet_outlined,
                permissionCode: 'settlement.view',
              ),
            );
          }
          break;
        case 'product':
  if (normalizedRole == 'merchant') {
    result.add(
      const BsMenuItem(
        title: 'Products',
        routePath: '/merchant/products',
        icon: Icons.inventory_2_outlined,
        permissionCode: 'product.view',
      ),
    );
  }
  break;
        case 'settings':
          final profileItem = normalizedRole == 'merchant'
              ? const BsMenuItem(
                  title: 'Merchant Profile',
                  routePath: '/merchant/profile',
                  icon: Icons.storefront_outlined,
                  permissionCode: 'settings.view',
                )
              : const BsMenuItem(
                  title: 'User Profile',
                  routePath: '/settings/profile',
                  icon: Icons.person_outline,
                  permissionCode: 'settings.view',
                );

          result.add(
            BsMenuItem(
              title: 'Settings',
              routePath: profileItem.routePath,
              icon: Icons.settings_outlined,
              permissionCode: 'settings.view',
              children: [
                profileItem,
                const BsMenuItem(
                  title: 'System Settings',
                  routePath: '/settings/system',
                  icon: Icons.tune_outlined,
                  permissionCode: 'settings.view',
                ),
              ],
            ),
          );
          break;
      }
    }

    return result;
  }
}
