import 'package:formz/formz.dart';

enum InvalidConfirmPassword { empty, mismatch }

class ConfirmPasswordInput extends FormzInput<String, InvalidConfirmPassword> {
  final String password;

  const ConfirmPasswordInput.pure({this.password = '', String value = ''})
    : super.pure(value);

  const ConfirmPasswordInput.dirty({required this.password, String value = ''})
    : super.dirty(value);

  @override
  InvalidConfirmPassword? validator(String value) {
    if (value.isEmpty) return InvalidConfirmPassword.empty;
    if (value != password) return InvalidConfirmPassword.mismatch;
    return null;
  }

  String? get errorMessage => switch (displayError) {
    InvalidConfirmPassword.empty => 'Please confirm your password',
    InvalidConfirmPassword.mismatch => 'Passwords do not match',
    null => null,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ConfirmPasswordInput &&
        other.value == value &&
        other.isPure == isPure &&
        other.password == password;
  }

  @override
  int get hashCode => Object.hash(value, isPure, password);
}
