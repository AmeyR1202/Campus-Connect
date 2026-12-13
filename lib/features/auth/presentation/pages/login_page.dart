import 'package:auto_route/auto_route.dart';
import 'package:campus_connect/core/responsive/responsive_scope.dart';
import 'package:campus_connect/core/routes/app_router.gr.dart';
import 'package:campus_connect/core/theme/app_colors.dart';
import 'package:campus_connect/core/theme/app_spacing.dart';
import 'package:campus_connect/core/theme/app_typography.dart';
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
    final tokens = context.tokens;
    final typo = context.typo;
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
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: tokens.formMaxWidth),
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.horizontalPadding,
                        vertical: tokens.gapSm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const AuthHeader(),
                          SizedBox(height: tokens.gapMd),

                          const AuthHeroHeader(
                            eyebrow: 'BACK TO YOUR COMMUNITY',
                            title: 'Good to have\nyou back.',
                            subtitle:
                                'Log in to pick up where campus left off.',
                          ),
                          SizedBox(height: tokens.gapMd),

                          SocialAuthSection(
                            dividerText: 'or log in with email',
                            isLoading: isLoading,
                          ),
                          SizedBox(height: tokens.gapMd),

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
                                  SizedBox(height: tokens.gapMd),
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
                          SizedBox(height: tokens.gapXs),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                context.router.push(
                                  const ForgotPasswordRoute(),
                                );
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Forgot password?',
                                style: typo.label.copyWith(
                                  color: AppColors.inkBlack,
                                ),
                              ),
                            ),
                          ),

                          const Spacer(),
                          SizedBox(height: tokens.gapMd),

                          AppButton(
                            text: 'Log in',
                            variant: AppButtonVariant.dark,
                            isLoading: isLoading,
                            trailing: const Icon(
                              Icons.arrow_forward,
                              size: AppSpacing.iconSm,
                            ),
                            onPressed: _handleLogin,
                          ),
                          SizedBox(height: tokens.gapMd),

                          Center(
                            child: Text(
                              'Your campus is waiting.',
                              textAlign: TextAlign.center,
                              style: typo.headlineItalic.copyWith(
                                color: AppColors.pebbleGrey,
                              ),
                            ),
                          ),
                          SizedBox(height: tokens.gapSm),
                          Center(
                            child: GestureDetector(
                              onTap: () {
                                context.router.push(const SignUpRoute());
                              },
                              child: Text.rich(
                                TextSpan(
                                  text: 'New around here?  ',
                                  style: typo.body.copyWith(
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.inkBlack,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Create an account',
                                      style: typo.body.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.inkBlack,
                                      ),
                                    ),
                                  ],
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                          SizedBox(height: tokens.gapSm),
                          Center(
                            child: Text(
                              'By continuing, you agree to our\nTerms of Use and Privacy Policy.',
                              textAlign: TextAlign.center,
                              style: typo.caption.copyWith(
                                height: 1.4,
                                color: AppColors.pebbleGrey,
                              ),
                            ),
                          ),
                          SizedBox(height: tokens.gapXs),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
