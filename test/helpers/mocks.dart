import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_repository.dart';
import 'package:parallax_mobile_app/features/auth/data/auth_session.dart';
import 'package:parallax_mobile_app/features/auth/data/merchant.dart';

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
