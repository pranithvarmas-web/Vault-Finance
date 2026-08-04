import 'package:equatable/equatable.dart';

/// A minimal authenticated user. Pure domain type — no serialization here.
class AuthUser extends Equatable {
  const AuthUser({required this.id, this.email});

  final String id;
  final String? email;

  @override
  List<Object?> get props => [id, email];
}
