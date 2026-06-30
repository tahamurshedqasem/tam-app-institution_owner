import '../../../core/constants/user_role.dart';

class UserModel {
  final String name;
  final String phone;
  final UserRole role;

  UserModel({required this.name, required this.phone, required this.role});
}
