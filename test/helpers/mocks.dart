import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';
import 'package:parallax_mobile_app/features/auth/data/session_repository.dart';

/// A mocktail fake of [AuthRepository].
class MockAuthRepository extends Mock implements AuthRepository {}

/// The demo merchant from the mock.
const demoMerchant = Merchant(
  id: 'MC-0002',
  name: 'Iphone Store',
  email: 'nadeesha@iphonestore.lk',
);

/// The session the mock returns for the demo credentials.
const demoSession = AuthSession(token: 'mock-token', merchant: demoMerchant);

/// Successful session operations unless a test overrides a response.
class MockSessionRepository extends Mock implements SessionRepository {
  /// Stubs the default lifecycle.
  MockSessionRepository() {
    when(restore).thenAnswer((_) async => const Ok(null));
    when(() => start(demoSession, rememberMe: any(named: 'rememberMe')))
        .thenAnswer((_) async => const Ok(null));
    when(signInAnonymously).thenAnswer((_) async => const Ok(null));
    when(logout).thenAnswer((_) async => const Ok(null));
  }
}
