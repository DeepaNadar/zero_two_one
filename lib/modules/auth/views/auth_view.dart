import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_scaffold.dart';
import '../../../shared/widgets/mpin_indicators.dart';
import '../../../shared/widgets/numeric_keypad.dart';
import '../controllers/auth_controller.dart';
import '../widgets/password_form.dart';

class AuthView extends GetView<AuthController> {
  const AuthView({super.key});

  @override
  Widget build(BuildContext context) => AppScaffold(
    body: GetBuilder<AuthController>(
      builder: (auth) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 2 * AppSpacing.md).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Brand(),
                    const SizedBox(height: AppSpacing.lg),
                    switch (auth.stage) {
                      AuthStage.password => PasswordForm(auth: auth),
                      AuthStage.setup ||
                      AuthStage.confirm ||
                      AuthStage.unlock => _MpinForm(auth: auth),
                      AuthStage.splash ||
                      AuthStage.authenticated => _Splash(auth: auth),
                    },
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.show_chart, size: 22, color: AppColors.surface),
      ),
      const SizedBox(width: AppSpacing.sm),
      Expanded(
        child: Text(
          AppConstants.name,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    ],
  );
}

class _Splash extends StatelessWidget {
  const _Splash({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final error = auth.error;
    if (error == null) return const LinearProgressIndicator(minHeight: 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthError(error),
        const SizedBox(height: AppSpacing.md),
        AppButton(label: 'Try again', onPressed: auth.restore, busy: auth.busy),
      ],
    );
  }
}

class _MpinForm extends StatelessWidget {
  const _MpinForm({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final (title, description, alternate) = switch (auth.stage) {
      AuthStage.setup => (
        'Set up MPIN',
        'Choose a four-digit MPIN for this device.',
        'Back to sign in',
      ),
      AuthStage.confirm => (
        'Confirm MPIN',
        'Enter your new MPIN again.',
        'Back to sign in',
      ),
      _ => (
        'Enter MPIN',
        'Enter your four-digit MPIN to sign in.',
        'Use password instead',
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          description,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        MpinIndicators(entered: auth.enteredDigits),
        const SizedBox(height: AppSpacing.sm),
        if (auth.error case final error?) AuthError(error),
        if (auth.busy) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: AppSpacing.sm),
        NumericKeypad(
          onDigit: auth.busy ? null : auth.enterDigit,
          onBackspace: auth.busy || auth.enteredDigits == 0
              ? null
              : auth.eraseDigit,
        ),
        TextButton(
          onPressed: auth.busy ? null : auth.usePassword,
          child: Text(alternate),
        ),
      ],
    );
  }
}
