import 'package:equatable/equatable.dart';

class CareerConsultation extends Equatable {
  const CareerConsultation({
    required this.id,
    required this.role,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    this.fullName,
    this.phone,
    this.responseMessage,
    this.completionMethod,
    this.receivedAt,
    this.completedAt,
    this.rating,
  });

  final String id;
  final String role;
  final String title;
  final String description;
  final String status;
  final DateTime createdAt;
  final String? fullName;
  final String? phone;
  final String? responseMessage;
  final String? completionMethod;
  final DateTime? receivedAt;
  final DateTime? completedAt;
  final int? rating;

  @override
  List<Object?> get props => [
    id,
    role,
    title,
    description,
    status,
    createdAt,
    fullName,
    phone,
    responseMessage,
    completionMethod,
    receivedAt,
    completedAt,
    rating,
  ];
}
