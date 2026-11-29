import 'package:campus_connect/core/forms/confirm_password_input.dart';
import 'package:campus_connect/core/forms/password_input.dart';
import 'package:campus_connect/features/auth/presentation/cubit/set_new_password_form_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

class SetNewPasswordFormCubit extends Cubit<SetNewPasswordFormState> {
  SetNewPasswordFormCubit() : super(const SetNewPasswordFormState());

  void passwordChanged(String value) {
    final password = state.password.isPure
        ? PasswordInput.pure(value)
        : PasswordInput.dirty(value);
    final confirmPassword = state.confirmPassword.isPure
        ? ConfirmPasswordInput.pure(
            password: value,
            value: state.confirmPassword.value,
          )
        : ConfirmPasswordInput.dirty(
            password: value,
            value: state.confirmPassword.value,
          );
    emit(state.copyWith(password: password, confirmPassword: confirmPassword));
  }

  void passwordUnfocused() {
    if (!state.password.isPure) return;
    emit(state.copyWith(password: PasswordInput.dirty(state.password.value)));
  }

  void confirmPasswordChanged(String value) {
    final confirmPassword = state.confirmPassword.isPure
        ? ConfirmPasswordInput.pure(
            password: state.password.value,
            value: value,
          )
        : ConfirmPasswordInput.dirty(
            password: state.password.value,
            value: value,
          );
    emit(state.copyWith(confirmPassword: confirmPassword));
  }

  void confirmPasswordUnfocused() {
    if (!state.confirmPassword.isPure) return;
    emit(
      state.copyWith(
        confirmPassword: ConfirmPasswordInput.dirty(
          password: state.password.value,
          value: state.confirmPassword.value,
        ),
      ),
    );
  }

  bool validate() {
    final password = PasswordInput.dirty(state.password.value);
    final confirmPassword = ConfirmPasswordInput.dirty(
      password: state.password.value,
      value: state.confirmPassword.value,
    );
    emit(state.copyWith(password: password, confirmPassword: confirmPassword));
    return Formz.validate([password, confirmPassword]);
  }
}

