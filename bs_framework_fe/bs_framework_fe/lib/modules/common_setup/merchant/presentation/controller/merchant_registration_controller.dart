/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_registration_controller.dart
Purpose      : Manages merchant registration page state.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/foundation.dart';

import '../../data/repository/merchant_repo.dart';
import '../../domain/model/merchant.dart';

class MerchantRegistrationController extends ChangeNotifier {
  MerchantRegistrationController(this._repository);

  final MerchantRepository _repository;

  bool _isLoading = false;
  String? _errorMessage;
  Merchant? _merchant;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Merchant? get merchant => _merchant;

  Future<bool> registerMerchant({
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
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _merchant = await _repository.registerMerchant(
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
      return true;
    } catch (error) {
      _errorMessage = error.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}