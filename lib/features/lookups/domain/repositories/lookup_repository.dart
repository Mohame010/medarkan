import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';

abstract interface class LookupRepository {
  Future<ApiResult<List<Governorate>>> getGovernorates();
  Future<ApiResult<List<University>>> getUniversities();
  Future<ApiResult<List<SyndicateBranch>>> getSyndicateBranches();
  Future<ApiResult<List<BarBranch>>> getBarBranches();
  Future<ApiResult<List<LegalSpecialty>>> getLegalSpecialties();
}
