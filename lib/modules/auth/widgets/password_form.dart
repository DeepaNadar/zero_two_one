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
          Text('Sign in', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Username',
            controller: _username,
            textInputAction: TextInputAction.next,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter your username.'
                : null,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            label: 'Password',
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
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Sign in', onPressed: _submit, busy: auth.busy),
          if (auth.hasMpin)
            TextButton(
              onPressed: auth.busy ? null : auth.backFromPassword,
              child: const Text('Use MPIN instead'),
            ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Demo access\nUsername: ${MockAuthRepository.username}  ·  Password: ${MockAuthRepository.password}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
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
