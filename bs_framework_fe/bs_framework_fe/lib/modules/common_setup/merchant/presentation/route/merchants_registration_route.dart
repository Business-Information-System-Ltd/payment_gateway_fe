
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_registration_controller.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_registration_page.dart';

class MerchantsRegistrationRoute extends ConsumerWidget {
  const MerchantsRegistrationRoute({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller =
        ref.read(merchantRegistrationControllerProvider);

    return MerchantRegistrationPage(
      gatewayId: 1,

      // CREATE
      onRegister: ({
        required int gatewayId,
        required String shopName,
        required String ownerName,
        required String businessName,
        required String email,
        required String address,
        required String phone,
        required String companyRegistrationNo,
        required String password,
      }) async {
        await controller.registerMerchant(
          gatewayId: gatewayId,
          shopName: shopName,
          ownerName: ownerName,
          businessName: businessName,
          email: email,
          address: address,
          phone: phone,
          companyRegistrationNo: companyRegistrationNo,
          password: password,
        );
      },

      // READ
      onLoadMerchants: () async {
        return controller.getMerchants();
      },

      // UPDATE
      onUpdate: ({
        required int id,
        required Map<String, dynamic> data,
      }) async {
        return controller.patchMerchant(
          id: id,
          data: data,
        );
      },

      // DELETE
      onDelete: (int id) async {
        await controller.deleteMerchant(id);
      },
    );
  }
}
