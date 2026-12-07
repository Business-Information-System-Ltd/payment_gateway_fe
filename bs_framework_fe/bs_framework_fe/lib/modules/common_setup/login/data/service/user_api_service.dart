/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : user_api_service.dart
 Purpose      : for user api service.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/


import 'package:flutter/material.dart';

import '../../../../../core/api/bs_api_client.dart';
import '../../../../../core/api/bs_crud_api_service.dart';

import '../dto/user_create_request_dto.dart';
import '../dto/user_dto.dart';
import '../dto/user_update_request_dto.dart';

class UserApiService {
  UserApiService(BsApiClient client)
      : _crud = BsCrudApiService(
          client: client,
          basePath: '/api/customers/',
        );

  final BsCrudApiService _crud;

  Future<List<UserDto>> getUsers({
    int? merchantId,
    String? search,
  }) async {
    final queryParameters = <String, dynamic>{};

    if (merchantId != null) {
      queryParameters['merchant'] = merchantId;
    }

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    final response = await _crud.list(
      queryParameters: queryParameters,
    );

    final results = response['results'];

    // Supports both paginated responses and a plain JSON list.
    final List<dynamic> items;
    if (results is List) {
      items = results;
    } else if (response['data'] is List) {
      items = response['data'] as List<dynamic>;
    } else {
      return [];
    }

    return items
        .whereType<Map>()
        .map(
          (item) => UserDto.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  Future<UserDto> getUserById(int id) async {
    final response = await _crud.getById(id);
    return UserDto.fromJson(response);
  }

  Future<UserDto> createUser(UserCreateRequestDto dto) async {
    // Do not log dto.toJson(): it contains the user's password.
    final response = await _crud.create(dto.toJson());
    return UserDto.fromJson(response);
  }

  Future<UserDto> updateUser(
    int id,
    UserUpdateRequestDto dto,
  ) async {
    // Do not log dto.toJson(): it may contain a new password.
    final response = await _crud.update(id, dto.toJson());
    return UserDto.fromJson(response);
  }

  Future<void> deleteUser(int id) {
    return _crud.delete(id);
  }
}
