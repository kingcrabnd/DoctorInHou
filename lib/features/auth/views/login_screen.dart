import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:doctor_in_hou/core/config/app_config.dart';
import 'package:doctor_in_hou/core/l10n/locale_controller.dart';
import 'package:doctor_in_hou/core/theme/app_colors.dart';
import 'package:doctor_in_hou/core/theme/app_spacing.dart';
import 'package:doctor_in_hou/core/utils/extensions/build_context_ext.dart';
import 'package:doctor_in_hou/core/utils/validators.dart';
import 'package:doctor_in_hou/core/widgets/app_button.dart';
import 'package:doctor_in_hou/core/widgets/app_text_field.dart';
import 'package:doctor_in_hou/features/auth/viewmodels/auth_viewmodel.dart';

/// Doctor Connect authentication screen bound to [authViewModelProvider].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();

    await ref.read(authViewModelProvider.notifier).signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  Future<void> _demoSignIn() async {
    FocusScope.of(context).unfocus();
    await ref.read(authViewModelProvider.notifier).signIn(
          email: 'dr.nguyen@doctorconnect.med',
          password: 'demo_password_123',
        );
  }

  Future<void> _keycloakSignIn() async {
    FocusScope.of(context).unfocus();
    await ref.read(authViewModelProvider.notifier).signInWithKeycloak();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authViewModelProvider);
    final config = ref.watch(appConfigProvider);

    ref.listen<AuthState>(authViewModelProvider, (previous, next) {
      final error = next.errorMessage;
      if (error != null && error != previous?.errorMessage) {
        context.showSnackBar(error, isError: true);
        ref.read(authViewModelProvider.notifier).clearError();
      }
    });

    final currentLang = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SizedBox(height: AppSpacing.lg),
                        // Brand Mark
                        Center(
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: <Color>[
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.xl),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.22),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.medical_services_rounded,
                              size: 38,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'Doctor Connect',
                          style: context.textTheme.labelLarge?.copyWith(
                            color: AppColors.primary,
                            letterSpacing: 0.6,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.loginTitle,
                          style: context.textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.loginTagline,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),

                        // Credentials Card (Mock mode) or Keycloak SSO Card (Live API mode)
                        if (config.useMockData) ...<Widget>[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  AppTextField(
                                    label: l10n.emailLabel,
                                    hintText: 'dr.nguyen@hospital.org',
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    prefixIcon: Icons.email_outlined,
                                    autofillHints: const <String>[
                                      AutofillHints.email,
                                    ],
                                    enabled: !authState.isLoading,
                                    validator: (value) => Validators.email(
                                      value,
                                      emptyMessage: l10n.emailRequired,
                                      invalidMessage: l10n.emailInvalid,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AppTextField(
                                    label: l10n.passwordLabel,
                                    hintText: l10n.passwordHint,
                                    controller: _passwordController,
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                    prefixIcon: Icons.lock_outline_rounded,
                                    autofillHints: const <String>[
                                      AutofillHints.password,
                                    ],
                                    enabled: !authState.isLoading,
                                    onFieldSubmitted: (_) => _submit(),
                                    validator: (value) => Validators.password(
                                      value,
                                      emptyMessage: l10n.passwordRequired,
                                      tooShortMessage: l10n.passwordTooShort,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppButton(
                                    label: l10n.signIn,
                                    isLoading: authState.isLoading,
                                    onPressed: _submit,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            onPressed: authState.isLoading ? null : _demoSignIn,
                            icon: const Icon(Icons.verified_user_outlined),
                            label: Text(l10n.continueAsDemoDoctor),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.demoHint,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodySmall?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ] else ...<Widget>[
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Text(
                                    l10n.keycloakAuthSubtitle,
                                    style: context.textTheme.bodyMedium?.copyWith(
                                      color:
                                          context.colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  AppButton(
                                    label: l10n.signInWithKeycloak,
                                    icon: Icons.verified_user_rounded,
                                    isLoading: authState.isLoading,
                                    onPressed: _keycloakSignIn,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Quick VI / EN language toggle
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.md,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: WidgetStateProperty.all(
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                ),
                segments: const <ButtonSegment<String>>[
                  ButtonSegment<String>(value: 'vi', label: Text('VI')),
                  ButtonSegment<String>(value: 'en', label: Text('EN')),
                ],
                selected: <String>{currentLang == 'en' ? 'en' : 'vi'},
                onSelectionChanged: (selection) {
                  ref
                      .read(localeControllerProvider.notifier)
                      .setLocale(Locale(selection.first));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
