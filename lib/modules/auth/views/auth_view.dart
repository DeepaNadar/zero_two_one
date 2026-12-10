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
      builder: (auth) {
        final password = auth.stage == AuthStage.password;
        final pin = switch (auth.stage) {
          AuthStage.setup || AuthStage.confirm || AuthStage.unlock => true,
          _ => false,
        };
        final inset = password ? AppSpacing.lg : AppSpacing.md;
        final top = pin ? 56.0 : 72.0;
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            key: ValueKey(auth.stage),
            padding: EdgeInsets.fromLTRB(inset, top, inset, AppSpacing.lg),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 360,
                  minHeight: (constraints.maxHeight - top - AppSpacing.lg)
                      .clamp(0.0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Brand(center: pin),
                        SizedBox(height: pin ? 40 : 48),
                        switch (auth.stage) {
                          AuthStage.password => PasswordForm(auth: auth),
                          AuthStage.setup ||
                          AuthStage.confirm ||
                          AuthStage.unlock => _MpinForm(auth: auth),
                          _ => _Splash(auth: auth),
                        },
                      ],
                    ),
                    if (password) const _SimulationNotice(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _Brand extends StatelessWidget {
  const _Brand({required this.center});

  final bool center;

  @override
  Widget build(BuildContext context) => Text(
    AppConstants.name,
    textAlign: center ? TextAlign.center : TextAlign.start,
    style: Theme.of(context).textTheme.titleLarge?.copyWith(
      fontSize: center ? 18 : 22,
      letterSpacing: -.5,
    ),
  );
}

class _SimulationNotice extends StatelessWidget {
  const _SimulationNotice();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const SizedBox(height: AppSpacing.md),
        Text(
          '${AppConstants.name} is a market simulation. Prices are simulated, no real orders are placed and no real money is used.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    ),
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
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 36),
        MpinIndicators(entered: auth.enteredDigits),
        const SizedBox(height: AppSpacing.sm),
        if (auth.error case final error?) AuthError(error),
        if (auth.busy) const LinearProgressIndicator(minHeight: 2),
        const SizedBox(height: 36),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: NumericKeypad(
            onDigit: auth.busy ? null : auth.enterDigit,
            onBackspace: auth.busy || auth.enteredDigits == 0
                ? null
                : auth.eraseDigit,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TextButton(
          onPressed: auth.busy ? null : auth.usePassword,
          child: Text(alternate),
        ),
      ],
    );
  }
}
