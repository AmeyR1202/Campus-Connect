import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/widgets/app_button.dart';
import 'package:campus_connect/core/widgets/app_text_field.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_event.dart';
import 'package:campus_connect/features/auth/presentation/bloc/auth_state.dart';
import 'package:campus_connect/features/auth/presentation/cubit/sign_up_form_cubit.dart';
import 'package:campus_connect/features/auth/presentation/cubit/sign_up_form_state.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/auth_hero_header.dart';
import 'package:campus_connect/features/auth/presentation/widgets/social_auth_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpFormCubit(),
      child: const _SignUpView(),
    );
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  late final FocusNode _nameFocusNode;
  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;

  @override
  void initState() {
    super.initState();
    _nameFocusNode = FocusNode()
      ..addListener(() {
        if (!_nameFocusNode.hasFocus) {
          context.read<SignUpFormCubit>().nameUnfocused();
        }
      });
    _emailFocusNode = FocusNode()
      ..addListener(() {
        if (!_emailFocusNode.hasFocus) {
          context.read<SignUpFormCubit>().emailUnfocused();
        }
      });
    _passwordFocusNode = FocusNode()
      ..addListener(() {
        if (!_passwordFocusNode.hasFocus) {
          context.read<SignUpFormCubit>().passwordUnfocused();
        }
      });
  }

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _handleSignUp() {
    final cubit = context.read<SignUpFormCubit>();
    if (cubit.validate()) {
      context.read<AuthBloc>().add(
        SignUpSubmitted(
          username: cubit.state.name.value.trim(),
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
                    eyebrow: 'YOUR CAMPUS STARTS HERE',
                    title: 'Make yourself\nat home.',
                    subtitle: 'Create your account. Find your community.',
                  ),
                  const SizedBox(height: 24),

                  SocialAuthSection(
                    dividerText: 'or sign up with email',
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 24),

                  BlocBuilder<SignUpFormCubit, SignUpFormState>(
                    builder: (context, formState) {
                      return Column(
                        children: [
                          AppTextField(
                            label: 'Your name',
                            hintText: 'e.g. Alex',
                            focusNode: _nameFocusNode,
                            textInputAction: TextInputAction.next,
                            errorText: formState.name.errorMessage,
                            onChanged: context
                                .read<SignUpFormCubit>()
                                .nameChanged,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: 'Email address',
                            hintText: 'you@example.com',
                            focusNode: _emailFocusNode,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            errorText: formState.email.errorMessage,
                            onChanged: context
                                .read<SignUpFormCubit>()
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
                                .read<SignUpFormCubit>()
                                .passwordChanged,
                            onFieldSubmitted: (_) => _handleSignUp(),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  AppButton(
                    text: 'Sign up',
                    variant: AppButtonVariant.dark,
                    isLoading: isLoading,
                    trailing: const Icon(Icons.arrow_forward, size: 18),
                    onPressed: _handleSignUp,
                  ),
                  const SizedBox(height: 16),

                  const Center(
                    child: Text(
                      'By continuing, you agree to our\nTerms of Use and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.pebbleGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        context.router.replace(const LoginRoute());
                      },
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already have an account? ',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 13,
                            color: AppColors.pebbleGrey,
                          ),
                          children: [
                            TextSpan(
                              text: 'Log in',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.pureBlack,
                              ),
                            ),
                          ],
                        ),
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
