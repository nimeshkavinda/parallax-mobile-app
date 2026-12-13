import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/config/app_config.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/core/widgets/gradient_button.dart';
import 'package:parallax_mobile_app/core/widgets/powered_by_footer.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/login_state.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_state.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/view/login_screen.dart';

import '../../../helpers/mocks.dart';

const _config = AppConfig(
  mockBaseUrl: 'https://mock.test',
  merchantBrandName: 'Demo Courier',
);

final _email = find.byKey(const Key('login-email'));
final _password = find.byKey(const Key('login-password'));
final _submit = find.byKey(const Key('login-submit'));

late MockAuthRepository _auth;
late SessionCubit _session;

/// Makes the fake repository answer every login with [result].
void _answerLogin(FutureOr<Result<AuthSession>> Function() result) {
  when(
    () => _auth.login(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  ).thenAnswer((_) async => result());
}

/// Pumps the login screen with the real theme and returns its Cubit.
Future<LoginCubit> _pumpLogin(
  WidgetTester tester, {
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  _auth = MockAuthRepository();
  _session = SessionCubit(MockSessionRepository());
  final cubit = LoginCubit(authRepository: _auth);
  addTearDown(cubit.close);
  addTearDown(_session.close);
  await tester.pumpWidget(
    RepositoryProvider<AppConfig>.value(
      value: _config,
      child: BlocProvider<SessionCubit>.value(
        value: _session,
        child: MaterialApp(
          theme: buildAppTheme(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              disableAnimations: reduceMotion,
            ),
            child: child!,
          ),
          home: BlocProvider.value(value: cubit, child: const LoginScreen()),
        ),
      ),
    ),
  );
  return cubit;
}

Future<void> _fillAndSubmit(
  WidgetTester tester, {
  String password = 'demo1234',
}) async {
  await tester.enterText(_email, 'demo@example.com');
  await tester.enterText(_password, password);
  await _tapSubmit(tester);
}

bool _submitEnabled(WidgetTester tester) =>
    tester.widget<GradientButton>(_submit).onPressed != null;

TextField _field(WidgetTester tester, Finder finder) =>
    tester.widget<TextField>(finder);

Future<void> _tapSubmit(WidgetTester tester) async {
  await tester.ensureVisible(_submit);
  await tester.tap(_submit);
  await tester.pump();
}

void main() {
  testWidgets('shows brand, fields, Remember me, Log In and the footer', (
    tester,
  ) async {
    await _pumpLogin(tester);

    expect(find.text('Demo Courier'), findsOneWidget);
    expect(find.text('Remember Me'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text(PoweredByFooter.text), findsOneWidget);
    expect(find.textContaining('Forgot'), findsNothing);
  });

  testWidgets('field properties and one AutofillGroup', (tester) async {
    await _pumpLogin(tester);

    final email = _field(tester, _email);
    expect(email.keyboardType, TextInputType.emailAddress);
    expect(email.autofillHints, [AutofillHints.email]);
    expect(email.textInputAction, TextInputAction.next);

    final password = _field(tester, _password);
    expect(password.obscureText, isTrue);
    expect(password.autofillHints, [AutofillHints.password]);
    expect(password.textInputAction, TextInputAction.done);

    expect(find.byType(AutofillGroup), findsOneWidget);
    for (final field in [_email, _password]) {
      expect(
        find.ancestor(of: field, matching: find.byType(AutofillGroup)),
        findsOneWidget,
      );
    }
  });

  testWidgets('typing before the first submit shows no errors', (tester) async {
    await _pumpLogin(tester);

    await tester.enterText(_email, 'nadeesha@');
    await tester.pump();

    expect(find.text('Enter a valid email.'), findsNothing);
    expect(find.text('Enter your password.'), findsNothing);
  });

  testWidgets('empty submit shows both errors under the fields', (
    tester,
  ) async {
    await _pumpLogin(tester);

    await _tapSubmit(tester);

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('bad email shows only the email error', (tester) async {
    await _pumpLogin(tester);

    await tester.enterText(_email, 'nadeesha@');
    await tester.enterText(_password, 'secret');
    await _tapSubmit(tester);

    expect(find.text('Enter a valid email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsNothing);
  });

  testWidgets('after a failed submit the email error clears as typed', (
    tester,
  ) async {
    await _pumpLogin(tester);

    await tester.enterText(_email, 'nadeesha@');
    await _tapSubmit(tester);
    expect(find.text('Enter a valid email.'), findsOneWidget);

    await tester.enterText(_email, 'demo@example.com');
    await tester.pump();

    expect(find.text('Enter a valid email.'), findsNothing);
  });

  testWidgets('Next moves focus to password, done submits', (tester) async {
    final cubit = await _pumpLogin(tester);
    _answerLogin(() => const Ok(demoSession));

    await tester.enterText(_email, 'demo@example.com');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final passwordEditable = find.descendant(
      of: _password,
      matching: find.byType(EditableText),
    );
    expect(
      tester.widget<EditableText>(passwordEditable).focusNode.hasFocus,
      isTrue,
    );

    await tester.enterText(_password, 'secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(cubit.state.submission, const LoginSucceeded(demoSession));
  });

  testWidgets('done with empty fields runs the same submit as Log In', (
    tester,
  ) async {
    await _pumpLogin(tester);

    await tester.tap(_password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('eye toggle shows, then hides the password, with labels', (
    tester,
  ) async {
    await _pumpLogin(tester);

    expect(find.byTooltip(LoginScreen.showPasswordLabel), findsOneWidget);

    await tester.tap(find.byTooltip(LoginScreen.showPasswordLabel));
    await tester.pump();
    expect(_field(tester, _password).obscureText, isFalse);
    expect(find.byTooltip(LoginScreen.hidePasswordLabel), findsOneWidget);

    await tester.tap(find.byTooltip(LoginScreen.hidePasswordLabel));
    await tester.pump();
    expect(_field(tester, _password).obscureText, isTrue);
  });

  testWidgets('Remember me toggles from the checkbox and the label', (
    tester,
  ) async {
    final cubit = await _pumpLogin(tester);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(cubit.state.rememberMe, isTrue);

    await tester.tap(find.text('Remember Me'));
    await tester.pump();
    expect(cubit.state.rememberMe, isFalse);
  });

  testWidgets('while submitting, Log In shows a spinner and ignores taps', (
    tester,
  ) async {
    final pending = Completer<Result<AuthSession>>();
    await _pumpLogin(tester);
    _answerLogin(() => pending.future);

    await _fillAndSubmit(tester);

    expect(find.bySemanticsLabel(LoginScreen.submittingLabel), findsOneWidget);
    expect(find.text('Log In'), findsNothing);
    expect(_submitEnabled(tester), isFalse);
    final spinner = find.byType(CircularProgressIndicator);
    expect(spinner, findsOneWidget);
    expect(
      tester
          .widgetList<Opacity>(
            find.ancestor(of: spinner, matching: find.byType(Opacity)),
          )
          .every((widget) => widget.opacity == 1),
      isTrue,
    );

    await tester.tap(_submit, warnIfMissed: false);
    await tester.pump();
    verify(
      () => _auth.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).called(1);

    pending.complete(const Err(UnauthorizedFailure()));
    await tester.pump();
  });

  testWidgets('success hands the session to SessionCubit', (tester) async {
    await _pumpLogin(tester);
    _answerLogin(() => const Ok(demoSession));

    await _fillAndSubmit(tester);
    await tester.pump();

    expect(_session.state, const SessionSignedIn(demoMerchant));
  });

  final failures = <String, (AppFailure, String)>{
    '401': (const UnauthorizedFailure(), 'Wrong email or password.'),
    'offline': (
      const NetworkFailure(),
      "Can't reach the server. Check your connection and try again.",
    ),
    '5xx': (
      const ServerFailure(),
      'Something went wrong on our side. Try again in a moment.',
    ),
    'bad body': (const UnknownFailure(), 'Something went wrong. Try again.'),
  };
  failures.forEach((name, entry) {
    final (failure, copy) = entry;
    testWidgets('$name shows its copy, keeps the email, re-enables Log In', (
      tester,
    ) async {
      await _pumpLogin(tester);
      _answerLogin(() => Err(failure));

      await _fillAndSubmit(tester, password: 'wrong-password');
      await tester.pump();

      expect(find.text(copy), findsOneWidget);
      expect(_field(tester, _email).controller!.text, 'demo@example.com');
      expect(find.text('Log In'), findsOneWidget);
      expect(_submitEnabled(tester), isTrue);
      expect(_session.state, const SessionSignedOut());
    });
  });

  testWidgets('every tappable control is at least 48x48 and labelled', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpLogin(tester);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('renders without overflow at text scale 1.3 on 412x915', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpLogin(tester, textScale: 1.3);
    expect(tester.takeException(), isNull);

    await _tapSubmit(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Enter your email.'), findsOneWidget);
  });

  /// Finds the login illustration by the asset it shows.
  Finder illustration(String asset) => find.byWidgetPredicate(
    (widget) =>
        widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName == asset,
  );

  testWidgets('shows the animated illustration by default', (tester) async {
    await _pumpLogin(tester);
    expect(illustration(LoginScreen.animatedIllustration), findsOneWidget);
  });

  testWidgets('shows the still illustration when motion is reduced', (
    tester,
  ) async {
    await _pumpLogin(tester, reduceMotion: true);
    expect(illustration(LoginScreen.stillIllustration), findsOneWidget);
    expect(illustration(LoginScreen.animatedIllustration), findsNothing);
  });
}
