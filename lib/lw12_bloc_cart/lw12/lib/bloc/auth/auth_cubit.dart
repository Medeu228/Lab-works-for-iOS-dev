import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

/// Cubit = simple BLoC: the UI calls METHODS (login, logout),
/// the cubit answers with new STATES via emit().
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({this.delay = const Duration(milliseconds: 1500)})
    : super(const AuthInitial());

  /// Simulated network delay (tests pass Duration.zero).
  final Duration delay;

  static const validEmail = 'student@narxoz.kz';
  static const validPassword = '123456';

  Future<void> login(String email, String password) async {
    if (state is AuthLoading) return; // ignore double taps

    // 1. Loading -> the builder swaps the button for a spinner
    emit(const AuthLoading());

    // 2. "Network request"
    await Future.delayed(delay);
    if (isClosed) return; // the cubit may be closed while we waited

    // 3. Validation + result
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty || password.isEmpty) {
      emit(const AuthError('Please enter email and password'));
    } else if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      emit(const AuthError('Invalid email format'));
    } else if (password.length < 6) {
      emit(const AuthError('Password must be at least 6 characters'));
    } else if (cleanEmail != validEmail || password != validPassword) {
      emit(const AuthError('Wrong email or password'));
    } else {
      emit(
        AuthSuccess(username: cleanEmail.split('@').first, email: cleanEmail),
      );
    }
  }

  void logout() => emit(const AuthInitial());
}
