import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(
        context.read<AuthService>(),
        context.read<AuthCubit>(),
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Change Password'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: BlocConsumer<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state is PasswordChanged) {
              AppSnackbar.success(context, 'Password changed successfully!');
              final authState = context.read<AuthCubit>().state;
              if (authState is AuthAuthenticated) {
                switch (authState.user.role) {
                  case 'admin':
                    context.go('/admin');
                  case 'organizer':
                    context.go('/organizer');
                  default:
                    context.go('/home');
                }
              }
            } else if (state is PasswordChangeError) {
              AppSnackbar.error(context, state.message);
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    Text('Set New Password', style: AppTextStyles.heading2),
                    const SizedBox(height: 8),
                    Text(
                      'Welcome! Please change your password to continue.',
                      style: AppTextStyles.bodySecondary,
                    ),
                    const SizedBox(height: 32),
                    AppTextField(
                      label: 'New Password',
                      hint: 'Enter new password',
                      controller: _newPasswordController,
                      validator: Validators.password,
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureNew,
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscureNew
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary),
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Confirm Password',
                      hint: 'Confirm new password',
                      controller: _confirmController,
                      validator: (v) => Validators.confirmPassword(
                          v, _newPasswordController.text),
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.textSecondary),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),
                    const SizedBox(height: 32),
                    AppButton(
                      label: 'Change Password',
                      isLoading: state is PasswordChanging,
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context
                              .read<LoginCubit>()
                              .changePassword(_newPasswordController.text);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
