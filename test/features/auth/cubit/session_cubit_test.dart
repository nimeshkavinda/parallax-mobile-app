import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_cubit.dart';
import 'package:parallax_mobile_app/features/auth/cubit/session_state.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockAuthRepository auth;

  setUp(() {
    auth = MockAuthRepository();
    when(() => auth.logout()).thenAnswer((_) async => const Ok(null));
  });

  SessionCubit build() => SessionCubit(authRepository: auth);

  group('SessionCubit', () {
    test('starts signed out', () {
      expect(build().state, const SessionSignedOut());
    });

    blocTest<SessionCubit, SessionState>(
      'signedIn records the merchant',
      build: build,
      act: (cubit) => cubit.signedIn(demoSession),
      expect: () => [const SessionSignedIn(demoMerchant)],
    );

    blocTest<SessionCubit, SessionState>(
      'logout drops the token through the repository and signs out',
      build: build,
      seed: () => const SessionSignedIn(demoMerchant),
      act: (cubit) => cubit.logout(),
      expect: () => [const SessionSignedOut()],
      verify: (_) => verify(() => auth.logout()).called(1),
    );
  });
}
