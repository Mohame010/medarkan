import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/location/egypt_admin_location.dart';

abstract interface class EgyptLocationRepository {
  Future<ApiResult<List<EgyptCenter>>> getCentersForGovernorates(
    Iterable<int> governorateIds,
  );
}
