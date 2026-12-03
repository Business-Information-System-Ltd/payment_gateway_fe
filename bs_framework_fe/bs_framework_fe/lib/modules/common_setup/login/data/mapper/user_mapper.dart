import '../../domain/model/user.dart';
import '../dto/user_dto.dart';

class UserMapper {
  const UserMapper._();

  static User fromDto(UserDto dto) {
    return User(
      id: dto.id,
      merchant: dto.merchant,
      name: dto.name,
      phone: dto.phone,
      email: dto.email,
      username: dto.username,
      createdAt: dto.createdAt,
    );
  }
}