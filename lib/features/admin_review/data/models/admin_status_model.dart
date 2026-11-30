import 'package:medarkan/features/admin_review/domain/entities/admin_status.dart';

class AdminStatusModel extends AdminStatus {
  const AdminStatusModel({required super.isAdmin, required super.isAal2});

  factory AdminStatusModel.fromMap(Map<String, dynamic> map) =>
      AdminStatusModel(
        isAdmin: map['is_admin'] as bool? ?? false,
        isAal2: map['is_aal2'] as bool? ?? false,
      );
}
