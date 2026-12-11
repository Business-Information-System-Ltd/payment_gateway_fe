/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : bs_app_routes.dart
 Purpose      : go_router setup with BizSoft ERP shell integration.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/
import 'package:bizsoft_frontend_framework/modules/common_setup/login/route/customer_login_route.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../modules/settings/settings_profile_page.dart';
import '../modules/settings/settings_system_page.dart';
import '../sample/sample_home_page.dart';
import '../sample/material_widgets_gallery_page.dart';
import '../sample/sample_lookup_page.dart';
import '../sample/sample_master_form_page.dart';
import '../sample/sample_master_list_page.dart';
import '../sample/sample_report_page.dart';
import '../shared/layout/bs_app_shell.dart';
import 'bs_route_names.dart';
import 'package:bizsoft_frontend_framework/modules/settings/settings_profile_page.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_profile_page.dart';
class BsAppRoutes {
  const BsAppRoutes._();

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        // Add authentication redirect here later.
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          name: BsRouteNames.customerLogin,
          builder: (context, state) => const CustomerLoginRoute(),
        ),
        ShellRoute(
          builder: (context, state, child) => BsAppShell(child: child),
          routes: [
            GoRoute(
              name: BsRouteNames.customerDashboard,
              path: '/customer/dashboard',
              builder: (context, state) => const CustomerLoginSuccessPage(),
            ),
            GoRoute(
  name: BsRouteNames.merchantDashboard,
  path: '/merchant/dashboard',
  builder: (context, state) => const MerchantDashboardPage(),
),
GoRoute(
  name: BsRouteNames.merchantProfile,
  path: '/merchant/profile',
  builder: (context, state) => const MerchantProfilePage(),
),
            GoRoute(
              path: '/customer/profile',
              builder: (context, state) {
                return const SettingsProfilePage();
              },
            ),

            GoRoute(
              name: BsRouteNames.home,
              path: '/',
              builder: (context, state) => const SampleHomePage(),
            ),

            /*
            GoRoute(
              name: BsRouteNames.sampleMasterList,
              path: '/sample/master-list',
              builder: (context, state) => const SampleMasterListPage(),
            ),
            GoRoute(
              name: BsRouteNames.sampleMasterForm,
              path: '/sample/master-form',
              builder: (context, state) => const SampleMasterFormPage(),
            ),
            GoRoute(
              name: BsRouteNames.sampleLookup,
              path: '/sample/lookup',
              builder: (context, state) => const SampleLookupPage(),
            ),
            GoRoute(
              name: BsRouteNames.sampleReport,
              path: '/sample/report',
              builder: (context, state) => const SampleReportPage(),
            ),
            GoRoute(
              name: BsRouteNames.sampleMaterialWidgets,
              path: '/sample/material-widgets',
              builder: (context, state) => const MaterialWidgetsGalleryPage(),
            ),   */
            GoRoute(
              name: BsRouteNames.settingsProfile,
              path: '/settings/profile',
              builder: (context, state) => const SettingsProfilePage(),
            ),
            GoRoute(
              name: BsRouteNames.settingsSystem,
              path: '/settings/system',
              builder: (context, state) => const SettingsSystemPage(),
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text(state.error?.toString() ?? 'Page not found')),
      ),
    );
  }
}
