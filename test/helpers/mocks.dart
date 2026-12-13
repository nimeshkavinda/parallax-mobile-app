import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';
import 'package:parallax_mobile_app/features/auth/data/session_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_repository.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_snapshot.dart';
import 'package:parallax_mobile_app/features/dashboard/data/dashboard_stats.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_page.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_stat.dart';
import 'package:parallax_mobile_app/features/dashboard/data/status_statistics_repository.dart';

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

/// The six statuses on the mock's first `GET /dashboard/status` page.
const demoStatusPage1 = StatusPage(
  statuses: [
    StatusStat(
      status: 'Pickup Rider Assigned',
      orders: 76,
      deliveryCharge: 50371.5,
      ratio: 67,
    ),
    StatusStat(
      status: 'Picked Up',
      orders: 14,
      deliveryCharge: 9278,
      ratio: 12,
    ),
    StatusStat(
      status: 'Confirmed',
      orders: 9,
      deliveryCharge: 5964.25,
      ratio: 8,
    ),
    StatusStat(
      status: 'Cancelled',
      orders: 5,
      deliveryCharge: 3313.5,
      ratio: 4,
    ),
    StatusStat(status: 'Delivered', orders: 3, deliveryCharge: 1988, ratio: 3),
    StatusStat(
      status: 'Partially Delivered',
      orders: 2,
      deliveryCharge: 1325.75,
      ratio: 2,
    ),
  ],
  hasMore: true,
);

/// The three statuses on the mock's `GET /dashboard/status?page=2`.
const demoStatusPage2 = StatusPage(
  statuses: [
    StatusStat(status: 'Draft', orders: 2, deliveryCharge: 1325.5, ratio: 2),
    StatusStat(
      status: 'Rescheduled',
      orders: 1,
      deliveryCharge: 662.75,
      ratio: 1,
    ),
    StatusStat(
      status: 'Failed To Deliver',
      orders: 1,
      deliveryCharge: 662.75,
      ratio: 1,
    ),
  ],
  hasMore: false,
);

/// Returns the demo pages unless a test overrides a response.
class MockStatusStatisticsRepository extends Mock
    implements StatusStatisticsRepository {
  /// Stubs both pages as successful.
  MockStatusStatisticsRepository() {
    when(load).thenAnswer((_) async => const Ok(demoStatusPage1));
    when(() => load(page: 2))
        .thenAnswer((_) async => const Ok(demoStatusPage2));
  }
}
