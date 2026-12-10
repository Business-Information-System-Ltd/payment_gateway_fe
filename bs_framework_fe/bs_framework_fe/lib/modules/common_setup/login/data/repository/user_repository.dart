
import '../../domain/model/user.dart';
import '../dto/user_create_request_dto.dart';
import '../dto/user_update_request_dto.dart';
import '../mapper/user_mapper.dart';
import '../service/user_api_service.dart';
import '../dto/user_create_request_dto.dart';

class UserRepository {
  const UserRepository(this._apiService);

  final UserApiService _apiService;

  Future<User> createUser({
    required int merchantId,
    required String name,
    required String phone,
    required String email,
    required String username,
    required String password,
  }) async {
    final request = UserCreateRequestDto(
      merchantId: merchantId,
      name: name,
      phone: phone,
      email: email,
      username: username,
      password: password,
    );

    final dto = await _apiService.createUser(request);
    return UserMapper.fromDto(dto);
  }

  Future<User> getUserById(int id) async {
    final dto = await _apiService.getUserById(id);
    return UserMapper.fromDto(dto);
  }

  Future<List<User>> getUsers({
    int? merchantId,
    String? search,
  }) async {
    final dtos = await _apiService.getUsers(
      merchantId: merchantId,
      search: search,
    );

    return dtos.map(UserMapper.fromDto).toList();
  }

  Future<User> updateUser({
    required int id,
    int? merchantId,
    String? name,
    String? phone,
    String? email,
    String? username,
    String? password,
  }) async {
    final request = UserUpdateRequestDto(
      merchantId: merchantId,
      name: name,
      phone: phone,
      email: email,
      username: username,
      password: password,
    );

    final dto = await _apiService.updateUser(id, request);
    return UserMapper.fromDto(dto);
  }

  Future<void> deleteUser(int id) {
    return _apiService.deleteUser(id);
  }
  
}