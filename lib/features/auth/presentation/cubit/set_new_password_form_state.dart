import 'package:campus_connect/core/forms/confirm_password_input.dart';
import 'package:campus_connect/core/forms/password_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'set_new_password_form_state.freezed.dart';

@freezed
abstract class SetNewPasswordFormState
    with _$SetNewPasswordFormState, FormzMixin {
  const SetNewPasswordFormState._();

  const factory SetNewPasswordFormState({
    @Default(PasswordInput.pure()) PasswordInput password,
    @Default(ConfirmPasswordInput.pure()) ConfirmPasswordInput confirmPassword,
  }) = _SetNewPasswordFormState;

  @override
  List<FormzInput<dynamic, dynamic>> get inputs => [password, confirmPassword];
}

