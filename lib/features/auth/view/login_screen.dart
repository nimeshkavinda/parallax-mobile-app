import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/brand_slot.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/powered_by_footer.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

/// The login form, laid out as the Figma Login 12 frame.
///
/// Needs a `LoginCubit` above it, provided by the `/login` route. The view
/// keeps text controllers and focus nodes (UI plumbing) and forwards every
/// change to the Cubit, which owns the values and the validation.
class LoginScreen extends StatefulWidget {
  /// Creates the login screen.
  const LoginScreen({super.key});

  /// Semantic label of the eye button while the password is hidden.
  static const String showPasswordLabel = 'Show password';

  /// Semantic label of the eye button while the password is visible.
  static const String hidePasswordLabel = 'Hide password';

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

  void _submit() => context.read<LoginCubit>().submit();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final cubit = context.read<LoginCubit>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s6,
            vertical: AppSpacing.s5,
          ),
          child: BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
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
                  const SizedBox(height: AppSpacing.s2),
                  _RememberMe(
                    value: state.rememberMe,
                    onChanged: cubit.rememberMeChanged,
                    labelColor: colors.inkSecondary,
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  GradientButton(
                    key: const Key('login-submit'),
                    onPressed: _submit,
                    child: const Text('Log In'),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 240),
                      child: Image.asset(
                        'assets/images/illustration-delivery-640.png',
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
