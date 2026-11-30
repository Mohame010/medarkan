import 'package:medarkan/features/auth/domain/entities/auth_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

class AuthUserModel extends AuthUser {
  const AuthUserModel({required super.id, super.phone, super.email});

  factory AuthUserModel.fromSupabase(User user) {
    return AuthUserModel(id: user.id, phone: user.phone, email: user.email);
  }
}
