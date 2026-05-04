import 'package:equatable/equatable.dart';

sealed class DataState<T> extends Equatable {
  const DataState();

  @override
  List<Object?> get props => [];
}

final class DataSuccess<T> extends DataState<T> {
  const DataSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class DataFailure<T> extends DataState<T> {
  const DataFailure({required this.message, this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
