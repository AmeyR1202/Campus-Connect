import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/core/widgets/app_text_field.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/auth/presentation/cubit/set_new_password_form_cubit.dart';
import 'package:campus_connect/features/auth/presentation/cubit/set_new_password_form_state.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_icon_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class SetNewPasswordPage extends StatelessWidget {
  final String oobCode;
  final String email;

  const SetNewPasswordPage({
    super.key,
    required this.oobCode,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SetNewPasswordFormCubit(),
      child: _SetNewPasswordView(oobCode: oobCode, email: email),
    );
  }
}

class _SetNewPasswordView extends StatefulWidget {
  final String oobCode;
  final String email;

  const _SetNewPasswordView({required this.oobCode, required this.email});

  @override
  State<_SetNewPasswordView> createState() => _SetNewPasswordViewState();
}

class _SetNewPasswordViewState extends State<_SetNewPasswordView> {
  late final FocusNode _passwordFocusNode;
  late final FocusNode _confirmFocusNode;

  @override
  void initState() {
    super.initState();
    _passwordFocusNode = FocusNode()
      ..addListener(() {
        if (!_passwordFocusNode.hasFocus) {
          context.read<SetNewPasswordFormCubit>().passwordUnfocused();
        }
      });
    _confirmFocusNode = FocusNode()
      ..addListener(() {
        if (!_confirmFocusNode.hasFocus) {
          context.read<SetNewPasswordFormCubit>().confirmPasswordUnfocused();
        }
      });
  }

  @override
  void dispose() {
    _passwordFocusNode.dispose();
    _confirmFocusNode.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final cubit = context.read<SetNewPasswordFormCubit>();
    if (cubit.validate()) {
      context.read<AuthBloc>().add(
        ConfirmPasswordResetSubmitted(
          oobCode: widget.oobCode,
          newPassword: cubit.state.password.value,
          email: widget.email,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.maybeWhen(loading: () => true, orElse: () => false),
    );

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          ModalRoute.of(context)?.isCurrent ?? false,
      listener: (context, state) {
        state.whenOrNull(
          failure: (failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failure.message)));
          },
          passwordResetSuccess: (email) {
            context.router.replaceAll([
              const LoginRoute(),
              PasswordUpdatedRoute(email: email),
            ]);
          },
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.pureWhite,
        body: SafeArea(
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AuthHeader(
                        onBackPressed: () =>
                            context.router.replaceAll([const LoginRoute()]),
                      ),
                      const SizedBox(height: 28),
                      const AuthIconBadge(icon: Icons.lock_outline_rounded),
                      const SizedBox(height: 24),
                      const AuthHeroHeader(
                        eyebrow: 'A FRESH START',
                        title: 'New password.\nSame community.',
                        subtitle: 'Choose a new password for your account.',
                      ),
                      const SizedBox(height: 28),

                      // New password field
                      BlocSelector<
                        SetNewPasswordFormCubit,
                        SetNewPasswordFormState,
                        String?
                      >(
                        selector: (state) => state.password.errorMessage,
                        builder: (context, errorText) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              label: 'New password',
                              hintText: '••••••••••••',
                              isPassword: true,
                              focusNode: _passwordFocusNode,
                              textInputAction: TextInputAction.next,
                              errorText: errorText,
                              onChanged: context
                                  .read<SetNewPasswordFormCubit>()
                                  .passwordChanged,
                            ),
                            if (errorText == null) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Use at least 6 characters.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: AppColors.pebbleGrey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Confirm new password field
                      BlocSelector<
                        SetNewPasswordFormCubit,
                        SetNewPasswordFormState,
                        String?
                      >(
                        selector: (state) => state.confirmPassword.errorMessage,
                        builder: (context, errorText) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              label: 'Confirm new password',
                              hintText: '••••••••••••',
                              isPassword: true,
                              focusNode: _confirmFocusNode,
                              textInputAction: TextInputAction.done,
                              errorText: errorText,
                              onChanged: context
                                  .read<SetNewPasswordFormCubit>()
                                  .confirmPasswordChanged,
                              onFieldSubmitted: (_) => _handleSubmit(),
                            ),
                            if (errorText == null) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Re-enter your new password.',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontSize: 12,
                                  color: AppColors.pebbleGrey,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const Spacer(),
                      const SizedBox(height: 24),

                      AppButton(
                        text: 'Update password',
                        variant: AppButtonVariant.dark,
                        isLoading: isLoading,
                        trailing: const Icon(Icons.arrow_forward, size: 18),
                        onPressed: _handleSubmit,
                      ),
                      const SizedBox(height: 20),

                      Center(
                        child: GestureDetector(
                          onTap: () =>
                              context.router.replaceAll([const LoginRoute()]),
                          child: RichText(
                            text: const TextSpan(
                              text: 'Not now?  ',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                color: AppColors.pebbleGrey,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Back to log in',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.inkBlack,
                                    decoration: TextDecoration.underline,
                                    decorationColor: AppColors.inkBlack,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

