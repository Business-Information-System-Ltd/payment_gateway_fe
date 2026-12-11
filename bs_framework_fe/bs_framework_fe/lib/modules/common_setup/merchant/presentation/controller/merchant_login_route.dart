import 'package:bizsoft_frontend_framework/app/bs_route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_login_page.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_registration_page.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantLoginRoute extends ConsumerStatefulWidget {
  const MerchantLoginRoute({super.key, required this.apiService});

  final MerchantApiService apiService;

  @override
  ConsumerState<MerchantLoginRoute> createState() => _MerchantLoginRouteState();
}

class _MerchantLoginRouteState extends ConsumerState<MerchantLoginRoute> {
  bool _loading = false;

  Future<void> _login(String email, String password) async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      final response = await widget.apiService.loginMerchant(
        email: email.trim(),
        password: password,
      );

      final merchant = response['merchant'];
      if (merchant is! Map) {
        throw const FormatException(
          'Login response does not contain merchant data.',
        );
      }

      ref.read(merchantProfileProvider.notifier).state =
          Map<String, dynamic>.from(merchant);

      ref.read(merchantTokenProvider.notifier).state = response['token']
          ?.toString();

      if (!mounted) return;

      final shopName = (merchant['shop_name'] ?? 'Merchant').toString();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome $shopName'),
          backgroundColor: Colors.green,
        ),
      );

    context.goNamed(BsRouteNames.home);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openRegistration() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantRegistrationPage(
          apiService: widget.apiService,
          gatewayId: 1,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MerchantLoginPage(apiService: widget.apiService),
        if (_loading)
          Positioned.fill(
            child: AbsorbPointer(
              child: Container(
                color: Colors.black45,
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
          ),
      ],
    );
  }
}
