import 'package:equatable/equatable.dart';
import 'package:medarkan/core/error/failures.dart';

sealed class ApiResult<T> extends Equatable {
  const ApiResult();

  const factory ApiResult.success(T data) = SuccessResult<T>;
  const factory ApiResult.failure(Failure failure) = FailureResult<T>;

  bool get isSuccess => this is SuccessResult<T>;
  bool get isFailure => this is FailureResult<T>;

  T? get dataOrNull => switch (this) {
    SuccessResult<T>(data: final data) => data,
    FailureResult<T>() => null,
  };

  Failure? get failureOrNull => switch (this) {
    SuccessResult<T>() => null,
    FailureResult<T>(failure: final failure) => failure,
  };

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) => switch (this) {
    SuccessResult<T>(data: final d) => success(d),
    FailureResult<T>(failure: final f) => failure(f),
  };
}

final class SuccessResult<T> extends ApiResult<T> {
  const SuccessResult(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class FailureResult<T> extends ApiResult<T> {
  const FailureResult(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
