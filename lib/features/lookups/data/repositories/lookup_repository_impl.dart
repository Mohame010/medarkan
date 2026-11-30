import 'dart:io';
import 'package:medarkan/core/error/api_result.dart';
import 'package:medarkan/core/error/failures.dart';
import 'package:medarkan/core/utils/app_logger.dart';
import 'package:medarkan/features/lookups/domain/entities/governorate.dart';
import 'package:medarkan/features/lookups/domain/entities/university.dart';
import 'package:medarkan/features/lookups/domain/entities/syndicate_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/bar_branch.dart';
import 'package:medarkan/features/lookups/domain/entities/legal_specialty.dart';
import 'package:medarkan/features/lookups/domain/repositories/lookup_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// In-memory caching lookup repository.
/// - Never caches a failed or empty result.
/// - Deduplicates concurrent in-flight requests via a single Future.
class LookupRepositoryImpl implements LookupRepository {
  LookupRepositoryImpl({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  List<Governorate>? _cachedGovernorates;
  List<University>? _cachedUniversities;
  List<SyndicateBranch>? _cachedSyndicateBranches;
  List<BarBranch>? _cachedBarBranches;
  List<LegalSpecialty>? _cachedLegalSpecialties;

  Future<ApiResult<List<Governorate>>>? _governoratesFuture;
  Future<ApiResult<List<University>>>? _universitiesFuture;
  Future<ApiResult<List<SyndicateBranch>>>? _syndicateBranchesFuture;
  Future<ApiResult<List<BarBranch>>>? _barBranchesFuture;
  Future<ApiResult<List<LegalSpecialty>>>? _legalSpecialtiesFuture;

  @override
  Future<ApiResult<List<BarBranch>>> getBarBranches() {
    if (_cachedBarBranches != null) {
      return Future.value(ApiResult.success(_cachedBarBranches!));
    }
    _barBranchesFuture ??= _fetchBarBranches().then((result) {
      _barBranchesFuture = null;
      return result;
    });
    return _barBranchesFuture!;
  }

  @override
  Future<ApiResult<List<LegalSpecialty>>> getLegalSpecialties() {
    if (_cachedLegalSpecialties != null) {
      return Future.value(ApiResult.success(_cachedLegalSpecialties!));
    }
    _legalSpecialtiesFuture ??= _fetchLegalSpecialties().then((result) {
      _legalSpecialtiesFuture = null;
      return result;
    });
    return _legalSpecialtiesFuture!;
  }

  Future<ApiResult<List<BarBranch>>> _fetchBarBranches() async {
    try {
      final response = await _client.from('bar_branches')
          .select('id, name_ar, name_en').eq('is_active', true).order('name_ar');
      final list = (response as List<dynamic>).map((row) {
        final map = row as Map<String, dynamic>;
        return BarBranch(
          id: (map['id'] as num).toInt(),
          nameAr: map['name_ar'] as String,
          nameEn: map['name_en'] as String,
        );
      }).toList(growable: false);
      if (list.isNotEmpty) _cachedBarBranches = list;
      return ApiResult.success(list);
    } on PostgrestException catch (error) {
      return ApiResult.failure(
        LookupFailure(message: error.message, code: error.code),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  Future<ApiResult<List<LegalSpecialty>>> _fetchLegalSpecialties() async {
    try {
      final response = await _client.from('legal_specialties')
          .select('code, name_ar, name_en').eq('is_active', true)
          .order('sort_order');
      final list = (response as List<dynamic>).map((row) {
        final map = row as Map<String, dynamic>;
        return LegalSpecialty(
          code: map['code'] as String,
          nameAr: map['name_ar'] as String,
          nameEn: map['name_en'] as String,
        );
      }).toList(growable: false);
      if (list.isNotEmpty) _cachedLegalSpecialties = list;
      return ApiResult.success(list);
    } on PostgrestException catch (error) {
      return ApiResult.failure(
        LookupFailure(message: error.message, code: error.code),
      );
    } on SocketException {
      return const ApiResult.failure(NetworkFailure());
    } catch (_) {
      return const ApiResult.failure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<List<Governorate>>> getGovernorates() {
    if (_cachedGovernorates != null) {
      return Future.value(ApiResult.success(_cachedGovernorates!));
    }
    _governoratesFuture ??= _fetchGovernorates().then((result) {
      _governoratesFuture = null;
      return result;
    });
    return _governoratesFuture!;
  }

  @override
  Future<ApiResult<List<University>>> getUniversities() {
    if (_cachedUniversities != null) {
      return Future.value(ApiResult.success(_cachedUniversities!));
    }
    _universitiesFuture ??= _fetchUniversities().then((result) {
      _universitiesFuture = null;
      return result;
    });
    return _universitiesFuture!;
  }

  @override
  Future<ApiResult<List<SyndicateBranch>>> getSyndicateBranches() {
    if (_cachedSyndicateBranches != null) {
      return Future.value(ApiResult.success(_cachedSyndicateBranches!));
    }
    _syndicateBranchesFuture ??= _fetchSyndicateBranches().then((result) {
      _syndicateBranchesFuture = null;
      return result;
    });
    return _syndicateBranchesFuture!;
  }

  Future<ApiResult<List<SyndicateBranch>>> _fetchSyndicateBranches() async {
    try {
      final response = await _client
          .from('syndicate_branches')
          .select('id, name_ar, name_en')
          .eq('is_active', true)
          .order('name_ar');
      final list = (response as List<dynamic>)
          .map((row) {
            final m = row as Map<String, dynamic>;
            return SyndicateBranch(
              id: (m['id'] as num).toInt(),
              nameAr: m['name_ar'] as String,
              nameEn: m['name_en'] as String,
            );
          })
          .toList(growable: false);
      if (list.isNotEmpty) _cachedSyndicateBranches = list;
      return ApiResult.success(list);
    } on PostgrestException catch (e) {
      AppLogger.warning('Fetch syndicate branches failed', error: e);
      return ApiResult.failure(LookupFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning(
        'Network failure on fetch syndicate branches',
        error: e,
      );
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on fetch syndicate branches', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  Future<ApiResult<List<Governorate>>> _fetchGovernorates() async {
    try {
      final response = await _client
          .from('governorates')
          .select('id, name_ar, name_en')
          .eq('is_active', true)
          .order('name_ar');

      final list = (response as List<dynamic>)
          .map((row) {
            final m = row as Map<String, dynamic>;
            return Governorate(
              id: (m['id'] as num).toInt(),
              nameAr: m['name_ar'] as String,
              nameEn: m['name_en'] as String,
            );
          })
          .toList(growable: false);

      if (list.isNotEmpty) {
        _cachedGovernorates = list;
      }
      return ApiResult.success(list);
    } on PostgrestException catch (e) {
      AppLogger.warning('Fetch governorates failed', error: e);
      return ApiResult.failure(LookupFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on fetch governorates', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on fetch governorates', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }

  Future<ApiResult<List<University>>> _fetchUniversities() async {
    try {
      final response = await _client
          .from('universities')
          .select('id, name_ar, name_en, governorate_id')
          .eq('is_active', true)
          .order('name_ar');

      final list = (response as List<dynamic>)
          .map((row) {
            final m = row as Map<String, dynamic>;
            return University(
              id: (m['id'] as num).toInt(),
              nameAr: m['name_ar'] as String,
              nameEn: m['name_en'] as String,
              governorateId: (m['governorate_id'] as num).toInt(),
            );
          })
          .toList(growable: false);

      if (list.isNotEmpty) {
        _cachedUniversities = list;
      }
      return ApiResult.success(list);
    } on PostgrestException catch (e) {
      AppLogger.warning('Fetch universities failed', error: e);
      return ApiResult.failure(LookupFailure(message: e.message, code: e.code));
    } on SocketException catch (e) {
      AppLogger.warning('Network failure on fetch universities', error: e);
      return const ApiResult.failure(NetworkFailure());
    } catch (e) {
      AppLogger.error('Unexpected error on fetch universities', error: e);
      return ApiResult.failure(UnknownFailure(message: e.toString()));
    }
  }
}
