import 'package:flutter_bloc/flutter_bloc.dart';

// ─── State ───────────────────────────────────────────────────────────────────

class PasswordState {
  final bool isObscured;
  final String password;
  final String? errorMessage;

  const PasswordState({
    this.isObscured = true,
    this.password = '',
    this.errorMessage,
  });

  bool get isValid => errorMessage == null && password.isNotEmpty;

  PasswordState copyWith({
    bool? isObscured,
    String? password,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PasswordState(
      isObscured: isObscured ?? this.isObscured,
      password: password ?? this.password,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

// ─── Cubit ───────────────────────────────────────────────────────────────────

class PasswordCubit extends Cubit<PasswordState> {
  PasswordCubit() : super(const PasswordState());

  /// Toggle show / hide password
  void toggleVisibility() {
    emit(state.copyWith(isObscured: !state.isObscured));
  }

  /// Called on every keystroke — validates live
  void onPasswordChanged(String value) {
    final error = _validate(value);
    emit(state.copyWith(
      password: value,
      errorMessage: error,
      clearError: error == null,
    ));
  }

  /// Full validation on submit
  void submit() {
    final error = _validate(state.password);
    if (error != null) {
      emit(state.copyWith(errorMessage: error));
      return;
    }
    // ✅ Password is valid — handle login / next step here
    emit(state.copyWith(clearError: true));
  }

  // ─── Private ─────────────────────────────────────────────────────────────

  String? _validate(String value) {
    if (value.isEmpty) return null; // don't show error before user types

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    final hasNumber = value.contains(RegExp(r'[0-9]'));
    if (!hasNumber) {
      return 'Password must contain at least one number';
    }

    final hasSpecial = value.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=\[\]\\;/]'));
    if (!hasSpecial) {
      return 'Password must contain a special character e.g. !@#\$';
    }

    return null; // ✅ all good
  }
}
