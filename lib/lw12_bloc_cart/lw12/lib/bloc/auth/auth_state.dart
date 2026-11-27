import 'package:equatable/equatable.dart';

/// All possible states of the login process.
/// `sealed` = no other subclasses can exist outside this file, so a
/// `switch` over AuthState is checked by the compiler for completeness.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Nothing happened yet (the login form is empty).
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Request "in flight" -> show a spinner instead of the button.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Logged in.
class AuthSuccess extends AuthState {
  final String username;
  final String email;

  const AuthSuccess({required this.username, required this.email});

  @override
  List<Object?> get props => [username, email];
}

/// Login failed -> red SnackBar with this message.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
