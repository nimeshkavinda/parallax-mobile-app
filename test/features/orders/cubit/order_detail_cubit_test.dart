import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/cubit/order_detail_cubit.dart';
import 'package:parallax_mobile_app/features/orders/cubit/order_detail_state.dart';
import 'package:parallax_mobile_app/features/orders/cubit/remark_validators.dart';
import 'package:parallax_mobile_app/features/orders/data/order_detail.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/remark.dart';

class _Repository extends Mock implements OrdersRepository {}

final _now = DateTime.utc(2023, 6, 9, 10, 30);
final _older = Remark(
  author: 'Mr. John Deo',
  text: 'Stock sold out',
  createdAt: DateTime.utc(2023, 6, 8),
);
final _detail = OrderDetail(
  id: 'CF0003034',
  status: 'Confirmed',
  cod: 250,
  weight: '1kg',
  createdAt: DateTime.utc(2023, 6, 2),
  summary: const [],
  remarks: [_older],
);
final _added = Remark(
  author: 'Iphone Store',
  text: 'Customer asked for evening delivery',
  createdAt: _now,
);

void main() {
  late _Repository repository;

  setUpAll(() => registerFallbackValue(_added));
  setUp(() {
    repository = _Repository();
    when(() => repository.fetchOrder('CF0003034'))
        .thenAnswer((_) async => Ok(_detail));
    when(() => repository.addRemark(any(), any()))
        .thenAnswer((call) async => Ok(call.positionalArguments[1] as Remark));
  });

  OrderDetailCubit build({bool composing = false}) => OrderDetailCubit(
    repository,
    orderId: 'CF0003034',
    author: 'Iphone Store',
    composing: composing,
    clock: () => _now,
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'load shows the order',
    build: build,
    act: (cubit) => cubit.load(),
    expect: () => [const OrderDetailLoading(), OrderDetailLoaded(_detail)],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'opened from Add remark, load lands on the form',
    build: () => build(composing: true),
    act: (cubit) => cubit.load(),
    expect: () => [
      const OrderDetailLoading(),
      OrderDetailLoaded(_detail, composing: true),
    ],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'a failed load shows the failure and Retry loads again',
    build: () {
      var calls = 0;
      when(() => repository.fetchOrder('CF0003034')).thenAnswer(
        (_) async => calls++ == 0 ? const Err(NotFoundFailure()) : Ok(_detail),
      );
      return build();
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.load();
    },
    expect: () => [
      const OrderDetailLoading(),
      const OrderDetailFailure(NotFoundFailure()),
      const OrderDetailLoading(),
      OrderDetailLoaded(_detail),
    ],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'an empty remark shows the error and adds nothing',
    build: build,
    seed: () => OrderDetailLoaded(_detail, composing: true),
    act: (cubit) => cubit.addRemark('   '),
    expect: () => [
      OrderDetailLoaded(
        _detail,
        composing: true,
        remarkError: remarkRequiredMessage,
      ),
    ],
    verify: (_) => verifyNever(() => repository.addRemark(any(), any())),
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'typing a valid remark clears the error',
    build: build,
    seed: () => OrderDetailLoaded(
      _detail,
      composing: true,
      remarkError: remarkRequiredMessage,
    ),
    act: (cubit) => cubit.remarkChanged('C'),
    expect: () => [OrderDetailLoaded(_detail, composing: true)],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'a valid remark goes on top with the merchant and time, and the form closes',
    build: build,
    seed: () => OrderDetailLoaded(_detail, composing: true),
    act: (cubit) => cubit.addRemark('  Customer asked for evening delivery '),
    expect: () => [
      OrderDetailLoaded(
        _detail.copyWith(remarks: [_added, _older]),
        addedCount: 1,
      ),
    ],
    verify: (_) => verify(() => repository.addRemark('CF0003034', _added)),
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'a failed add keeps the form open and reports the failure',
    build: () {
      when(() => repository.addRemark(any(), any()))
          .thenAnswer((_) async => const Err(UnknownFailure()));
      return build();
    },
    seed: () => OrderDetailLoaded(_detail, composing: true),
    act: (cubit) => cubit.addRemark('Hello'),
    expect: () => [
      OrderDetailLoaded(
        _detail,
        composing: true,
        addFailure: const UnknownFailure(),
      ),
    ],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'a repeat failure clears the old one first, so it is reported again',
    build: () {
      when(() => repository.addRemark(any(), any()))
          .thenAnswer((_) async => const Err(UnknownFailure()));
      return build();
    },
    seed: () => OrderDetailLoaded(
      _detail,
      composing: true,
      addFailure: const UnknownFailure(),
    ),
    act: (cubit) => cubit.addRemark('Hello'),
    expect: () => [
      OrderDetailLoaded(_detail, composing: true),
      OrderDetailLoaded(
        _detail,
        composing: true,
        addFailure: const UnknownFailure(),
      ),
    ],
  );

  blocTest<OrderDetailCubit, OrderDetailState>(
    'the form opens and closes over the details',
    build: build,
    seed: () => OrderDetailLoaded(_detail),
    act: (cubit) => cubit
      ..startComposing()
      ..stopComposing(),
    expect: () => [
      OrderDetailLoaded(_detail, composing: true),
      OrderDetailLoaded(_detail),
    ],
  );
}
