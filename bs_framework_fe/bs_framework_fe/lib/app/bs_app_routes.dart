
/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : bs_app_routes.dart
 Purpose      : go_router setup with BizSoft ERP shell integration.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/route/merchants_registration_route.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/login/route/customer_login_route.dart';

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



// TODO:
// Import your actual MerchantsRegistrationPage file here.
// Example:
// import '../modules/merchants/registration/presentation/pages/merchants_registration_page.dart';

// TODO:
// Import the file containing CustomerLoginSuccessPage here.

class BsAppRoutes {
  const BsAppRoutes._();

  static GoRouter createRouter() {
    return GoRouter(
      initialLocation: '/login',

      redirect: (context, state) {
        // Authentication redirect can be added here later.
        return null;
      },

      routes: [
        // ============================================================
        // CUSTOMER LOGIN
        // ============================================================

        GoRoute(
          path: '/login',
          name: BsRouteNames.customerLogin,
          builder: (context, state) {
            return const CustomerLoginRoute();
          },
        ),
        GoRoute(
        path: '/merchants/register',
        name: 'merchantsRegister',
        builder: (context, state) {
        return const MerchantsRegistrationRoute();
        },
        ),

        // ============================================================
        // MERCHANTS REGISTRATION
        // ============================================================

        // TODO:
        // Uncomment after importing the actual registration page.
        //
        // GoRoute(
        //   path: '/merchants/register',
        //   name: 'merchantsRegister',
        //   builder: (context, state) {
        //     return const MerchantsRegistrationPage();
        //   },
        // ),

        // ============================================================
        // APPLICATION SHELL
        // ============================================================

        ShellRoute(
          builder: (context, state, child) {
            return BsAppShell(child: child);
          },

          routes: [
            // --------------------------------------------------------
            // CUSTOMER DASHBOARD
            // --------------------------------------------------------

            // TODO:
            // Add the correct import for CustomerLoginSuccessPage.
            //
            // GoRoute(
            //   name: BsRouteNames.customerDashboard,
            //   path: '/customer/dashboard',
            //   builder: (context, state) {
            //     return const CustomerLoginSuccessPage();
            //   },
            // ),

            // --------------------------------------------------------
            // CUSTOMER PROFILE
            // --------------------------------------------------------

            GoRoute(
              path: '/customer/profile',
              builder: (context, state) {
                return const SettingsProfilePage();
              },
            ),

            // --------------------------------------------------------
            // DEFAULT DASHBOARD
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.home,
              path: '/',
              builder: (context, state) {
                return const SampleHomePage();
              },
            ),

            // --------------------------------------------------------
            // SAMPLE MASTER LIST
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.sampleMasterList,
              path: '/sample/master-list',
              builder: (context, state) {
                return const SampleMasterListPage();
              },
            ),

            // --------------------------------------------------------
            // SAMPLE MASTER FORM
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.sampleMasterForm,
              path: '/sample/master-form',
              builder: (context, state) {
                return const SampleMasterFormPage();
              },
            ),

            // --------------------------------------------------------
            // SAMPLE LOOKUP
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.sampleLookup,
              path: '/sample/lookup',
              builder: (context, state) {
                return const SampleLookupPage();
              },
            ),

            // --------------------------------------------------------
            // SAMPLE REPORT
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.sampleReport,
              path: '/sample/report',
              builder: (context, state) {
                return const SampleReportPage();
              },
            ),

            // --------------------------------------------------------
            // MATERIAL WIDGETS GALLERY
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.sampleMaterialWidgets,
              path: '/sample/material-widgets',
              builder: (context, state) {
                return const MaterialWidgetsGalleryPage();
              },
            ),

            // --------------------------------------------------------
            // SETTINGS PROFILE
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.settingsProfile,
              path: '/settings/profile',
              builder: (context, state) {
                return const SettingsProfilePage();
              },
            ),

            // --------------------------------------------------------
            // SETTINGS SYSTEM
            // --------------------------------------------------------

            GoRoute(
              name: BsRouteNames.settingsSystem,
              path: '/settings/system',
              builder: (context, state) {
                return const SettingsSystemPage();
              },
            ),
          ],
        ),
      ],

      // ==============================================================
      // ERROR PAGE
      // ==============================================================

      errorBuilder: (context, state) {
        return Scaffold(
          body: Center(
            child: Text(
              state.error?.toString() ?? 'Page not found',
            ),
          ),
        );
      },
    );
  }
}
