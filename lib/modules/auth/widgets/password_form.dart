import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/mock_auth_repository.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../controllers/auth_controller.dart';

class PasswordForm extends StatefulWidget {
  const PasswordForm({super.key, required this.auth});

  final AuthController auth;

  @override
  State<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<PasswordForm> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.auth.busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    widget.auth.signIn(_username.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome back',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Sign in to continue to your account.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            label: 'Username',
            labelAbove: true,
            controller: _username,
            textInputAction: TextInputAction.next,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter your username.'
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Password',
            labelAbove: true,
            controller: _password,
            obscureText: _hidePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            validator: (value) =>
                value == null || value.isEmpty ? 'Enter your password.' : null,
            suffixIcon: IconButton(
              tooltip: _hidePassword ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: Icon(
                _hidePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          if (auth.error case final error?) ...[
            const SizedBox(height: AppSpacing.sm),
            AuthError(error),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Sign in', onPressed: _submit, busy: auth.busy),
          if (auth.hasMpin)
            TextButton(
              onPressed: auth.busy ? null : auth.backFromPassword,
              child: const Text('Use MPIN instead'),
            ),
          const SizedBox(height: AppSpacing.md),
          Text.rich(
            const TextSpan(
              text: 'Demo access: ',
              children: [
                TextSpan(
                  text:
                      '${MockAuthRepository.username} / ${MockAuthRepository.password}',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(color: AppColors.negative),
    ),
  );
}
