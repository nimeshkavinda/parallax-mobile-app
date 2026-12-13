import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/widgets/brand_slot.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../cubit/session_cubit.dart';
import '../cubit/session_state.dart';

/// The login form, laid out as the Figma Login 12 frame.
///
/// Needs a `LoginCubit` above it, provided by the `/login` route, and the
/// app-wide `SessionCubit`. The view keeps text controllers and focus nodes
/// (UI plumbing) and forwards every change to the Cubit, which owns the
/// values, the validation and the login request. On success it hands the
/// session to `SessionCubit`, and the router moves on to the dashboard.
class LoginScreen extends StatefulWidget {
  /// Creates the login screen.
  const LoginScreen({super.key});

  /// Semantic label of the eye button while the password is hidden.
  static const String showPasswordLabel = 'Show password';

  /// Semantic label of the eye button while the password is visible.
  static const String hidePasswordLabel = 'Hide password';

  /// Semantic label of the spinner shown in Log In while the request runs.
  static const String submittingLabel = 'Logging in';

  /// Looping delivery illustration from the design.
  static const String animatedIllustration =
      'assets/images/illustration-delivery-animated.gif';

  /// Still frame of the illustration, shown when motion is reduced.
  static const String stillIllustration =
      'assets/images/illustration-delivery-640.png';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final session = context.read<SessionCubit>();
    if (session.state case SessionSignedOut(canSubmit: true)) {
      session.clearMessage();
      context.read<LoginCubit>().submit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final cubit = context.read<LoginCubit>();

    final sessionState = context.watch<SessionCubit>().state;
    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (previous, current) =>
          previous.submission != current.submission &&
          current.submission is LoginSucceeded,
      listener: (context, state) async {
        if (state.submission case LoginSucceeded(
          :final session,
          :final rememberMe,
        )) {
          final sessions = context.read<SessionCubit>();
          await sessions.signedIn(session, rememberMe: rememberMe);
          if (context.mounted && sessions.state is SessionSignedOut) {
            cubit.resetSubmission();
          }
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s6,
              vertical: AppSpacing.s5,
            ),
            child: BlocBuilder<LoginCubit, LoginState>(
              builder: (context, state) {
                final submission = state.submission;
                final submitting =
                    state.busy ||
                    sessionState is SessionSignedOut && sessionState.cleaning;
                final error = switch (submission) {
                  LoginFailed(:final failure) => failure,
                  _ =>
                    sessionState is SessionSignedOut
                        ? sessionState.failure
                        : null,
                };
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.s6 * 2),
                    const Center(child: BrandSlot()),
                    const SizedBox(height: AppSpacing.s6 * 3),
                    AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            key: const Key('login-email'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            autocorrect: false,
                            style: theme.textTheme.bodyMedium,
                            onChanged: cubit.emailChanged,
                            onSubmitted: (_) => _passwordFocus.requestFocus(),
                            decoration: InputDecoration(
                              hintText: 'Enter your email',
                              prefixIcon: const Icon(Icons.mail_outline),
                              errorText: state.emailError,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s5),
                          TextField(
                            key: const Key('login-password'),
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            obscureText: state.obscurePassword,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            autocorrect: false,
                            enableSuggestions: false,
                            style: theme.textTheme.bodyMedium,
                            onChanged: cubit.passwordChanged,
                            onSubmitted: (_) => _submit(),
                            decoration: InputDecoration(
                              hintText: 'Enter your password',
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(AppSpacing.s3),
                                child: Image.asset(
                                  'assets/images/icon-password-lock.png',
                                  width: 24,
                                  height: 24,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              errorText: state.passwordError,
                              suffixIcon: IconButton(
                                key: const Key('login-eye'),
                                tooltip: state.obscurePassword
                                    ? LoginScreen.showPasswordLabel
                                    : LoginScreen.hidePasswordLabel,
                                onPressed: cubit.toggleObscurePassword,
                                icon: Icon(
                                  state.obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (error != null) ...[
                      const SizedBox(height: AppSpacing.s3),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          failureMessage(error),
                          key: const Key('login-form-error'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.danger,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s2),
                    _RememberMe(
                      value: state.rememberMe,
                      onChanged: cubit.rememberMeChanged,
                      labelColor: colors.inkSecondary,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    if (error is SessionCleanupFailure)
                      TextButton(
                        onPressed: () => context.read<SessionCubit>().logout(),
                        child: const Text('Retry'),
                      )
                    else
                      GradientButton(
                        key: const Key('login-submit'),
                        busy: submitting,
                        onPressed: submitting ? null : _submit,
                        child: submitting
                            ? SizedBox.square(
                                dimension: AppSpacing.s5,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: theme.colorScheme.onPrimary,
                                  semanticsLabel: LoginScreen.submittingLabel,
                                ),
                              )
                            : const Text('Log In'),
                      ),
                    const SizedBox(height: AppSpacing.s6),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        // A still frame when the system asks for reduced
                        // motion, since the GIF loops forever.
                        child: Image.asset(
                          MediaQuery.disableAnimationsOf(context)
                              ? LoginScreen.stillIllustration
                              : LoginScreen.animatedIllustration,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    const PoweredByFooter(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Remember me checkbox with a tappable label, at least 48dp tall.
class _RememberMe extends StatelessWidget {
  const _RememberMe({
    required this.value,
    required this.onChanged,
    required this.labelColor,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        key: const Key('login-remember'),
        onTap: () => onChanged(!value),
        borderRadius: AppRadii.sm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSpacing.minTapTarget),
          child: Row(
            children: [
              Checkbox(
                value: value,
                onChanged: (checked) => onChanged(checked ?? false),
              ),
              Flexible(
                child: Text(
                  'Remember Me',
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(color: labelColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
