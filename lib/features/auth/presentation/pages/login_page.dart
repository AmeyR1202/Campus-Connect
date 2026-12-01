import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/core/widgets/app_text_field.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/auth/presentation/cubit/login_form_cubit.dart';
import 'package:campus_connect/features/auth/presentation/cubit/login_form_state.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/social_auth_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginFormCubit(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;

  @override
  void initState() {
    super.initState();
    _emailFocusNode = FocusNode()
      ..addListener(() {
        if (!_emailFocusNode.hasFocus) {
          context.read<LoginFormCubit>().emailUnfocused();
        }
      });
    _passwordFocusNode = FocusNode()
      ..addListener(() {
        if (!_passwordFocusNode.hasFocus) {
          context.read<LoginFormCubit>().passwordUnfocused();
        }
      });
  }

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleLogin() {
    final cubit = context.read<LoginFormCubit>();
    if (cubit.validate()) {
      context.read<AuthBloc>().add(
        LoginSubmitted(
          email: cubit.state.email.value.trim(),
          password: cubit.state.password.value,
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
          unverified: (_) =>
              context.router.replaceAll([const VerifyEmailRoute()]),
          authenticated: (_) =>
              context.router.replaceAll([const HomeRoute()]),
        );
      },
      child: Scaffold(
        backgroundColor: AppColors.pureWhite,
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AuthHeader(),
                  const SizedBox(height: 32),

                  const AuthHeroHeader(
                    eyebrow: 'BACK TO YOUR COMMUNITY',
                    title: 'Good to have\nyou back.',
                    subtitle: 'Log in to pick up where campus left off.',
                  ),
                  const SizedBox(height: 28),

                  SocialAuthSection(
                    dividerText: 'or log in with email',
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 24),

                  BlocBuilder<LoginFormCubit, LoginFormState>(
                    builder: (context, formState) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Email address',
                            hintText: 'you@example.com',
                            focusNode: _emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            errorText: formState.email.errorMessage,
                            onChanged: context
                                .read<LoginFormCubit>()
                                .emailChanged,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'Password',
                            hintText: '•••••••••',
                            focusNode: _passwordFocusNode,
                            isPassword: true,
                            textInputAction: TextInputAction.done,
                            errorText: formState.password.errorMessage,
                            onChanged: context
                                .read<LoginFormCubit>()
                                .passwordChanged,
                            onFieldSubmitted: (_) => _handleLogin(),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        context.router.push(const ForgotPasswordRoute());
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkBlack,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  AppButton(
                    text: 'Log in',
                    variant: AppButtonVariant.dark,
                    isLoading: isLoading,
                    trailing: const Icon(Icons.arrow_forward, size: 18),
                    onPressed: _handleLogin,
                  ),
                  const SizedBox(height: 28),

                  const Center(
                    child: Text(
                      'Your campus is waiting.',
                      style: TextStyle(
                        fontFamily: 'InstrumentSerif',
                        fontSize: 22,
                        fontStyle: FontStyle.italic,
                        color: AppColors.pebbleGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        context.router.push(const SignUpRoute());
                      },
                      child: RichText(
                        text: const TextSpan(
                          text: 'New around here?  ',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.inkBlack,
                          ),
                          children: [
                            TextSpan(
                              text: 'Create an account',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Center(
                    child: Text(
                      'By continuing, you agree to our\nTerms of Use and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.pebbleGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
