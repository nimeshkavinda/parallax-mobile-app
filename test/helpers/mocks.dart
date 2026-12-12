import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';
import 'package:parallax_mobile_app/features/auth/data/session_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_snapshot.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_stats.dart';

/// A mocktail fake of [AuthRepository].
class MockAuthRepository extends Mock implements AuthRepository {}

/// The demo merchant from the mock.
const demoMerchant = Merchant(
  id: 'MC-0002',
  name: 'Iphone Store',
  email: 'demo@example.com',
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

/// The numbers the mock's `GET /dashboard` returns.
const demoStats = DashboardStats(
  ordersCount: 3124,
  deliveryCharge: 4812.5,
  invoiceValue: 234112.75,
  pendingInvoice: 122318.0,
  paidInvoiceValue: 678742.25,
  approvedInvoice: 101095.5,
);

/// The mock's `GET /dashboard` body, matching [demoStats].
const demoDashboardBody =
    '{"orders":{"count":3124,"deliveryCharge":4812.5},'
    '"finance":{"invoiceValue":234112.75,"pendingInvoice":122318.0,'
    '"paidInvoiceValue":678742.25,"approvedInvoice":101095.5}}';

/// Returns [demoStats] fresh from the mock unless a test overrides it.
class MockDashboardRepository extends Mock implements DashboardRepository {
  /// Stubs a successful load.
  MockDashboardRepository() {
    when(load).thenAnswer(
      (_) async => const Ok(DashboardSnapshot(demoStats, fromCache: false)),
    );
  }
}
