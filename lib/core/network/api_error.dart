import 'package:equatable/equatable.dart';

class ApiError extends Equatable {
  const ApiError({required this.message, this.code});

  factory ApiError.fromJson(Map<String, dynamic> json) {
    return ApiError(
      message: json['message']?.toString() ?? 'Unknown error',
      code: json['code']?.toString(),
    );
  }

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
