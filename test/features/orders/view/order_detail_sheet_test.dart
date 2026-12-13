import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax_mobile_app/app/theme/app_theme.dart';
import 'package:parallax_mobile_app/core/errors/app_failure.dart';
import 'package:parallax_mobile_app/core/result/result.dart';
import 'package:parallax_mobile_app/features/orders/cubit/order_detail_cubit.dart';
import 'package:parallax_mobile_app/features/orders/data/order_detail.dart';
import 'package:parallax_mobile_app/features/orders/data/order_summary_block.dart';
import 'package:parallax_mobile_app/features/orders/data/orders_repository.dart';
import 'package:parallax_mobile_app/features/orders/data/remark.dart';
import 'package:parallax_mobile_app/features/orders/view/order_detail_sheet.dart';

class _Repository extends Mock implements OrdersRepository {}

OrderDetail _detail({List<Remark> remarks = const []}) => OrderDetail(
  id: 'CF0003034',
  status: 'Delivered',
  cod: 250,
  weight: '1kg',
  createdAt: DateTime(2023, 6, 2, 9, 19),
  summary: const [
    OrderSummaryBlock(title: 'Merchant Details', lines: ['Iphone Store']),
    OrderSummaryBlock(
      title: 'Customer Details',
      lines: ['Mr. John Deo', '12 Galle Road', 'Colombo 03', 'Sri Lanka'],
    ),
  ],
  orderHistory: const [
    OrderSummaryBlock(title: 'Collected', lines: ['Colombo']),
  ],
  invoiceHistory: const [
    OrderSummaryBlock(title: 'Approved', lines: ['LKR 250']),
  ],
  remarks: remarks,
);

final _remarks = [
  Remark(
    author: 'Mr. John Deo',
    text: 'Stock sold out',
    createdAt: DateTime(2023, 6, 8, 14, 58),
    readBy: 1,
  ),
  Remark(
    author: 'Pickup Rider',
    text: 'Customer not reachable.',
    tags: const ['Delivery'],
    createdAt: DateTime(2023, 6, 5, 11, 20),
  ),
];

void main() {
  late _Repository repository;

  setUpAll(() => registerFallbackValue(_remarks.first));
  setUp(() {
    repository = _Repository();
    when(() => repository.addRemark(any(), any()))
        .thenAnswer((call) async => Ok(call.positionalArguments[1] as Remark));
  });

  Future<void> show(
    WidgetTester tester,
    Result<OrderDetail> result, {
    bool composing = false,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    when(() => repository.fetchOrder('CF0003034'))
        .thenAnswer((_) async => result);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: BlocProvider(
          create: (_) => OrderDetailCubit(
            repository,
            orderId: 'CF0003034',
            author: 'Iphone Store',
            composing: composing,
            clock: () => DateTime(2023, 6, 9, 10, 30),
          )..load(),
          child: const OrderDetailSheet(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the summary, status chip and remarks newest first', (
    tester,
  ) async {
    await show(tester, Ok(_detail(remarks: _remarks)));
    expect(find.text('CF0003034'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(find.text('COD: Rs. 250.00'), findsOneWidget);
    expect(find.text('Created on: 02/06/2023 09:19'), findsOneWidget);
    expect(find.text('Customer Details'), findsOneWidget);
    expect(find.byType(Tab), findsNWidgets(3));
    expect(find.text('General Remark'), findsOneWidget);
    expect(find.text('Order History'), findsOneWidget);
    expect(find.text('Invoice History'), findsOneWidget);
    expect(find.byTooltip(OrderDetailSheet.closeLabel), findsOneWidget);

    await tester.tap(find.byTooltip(OrderDetailSheet.showRemarksLabel));
    await tester.pumpAndSettle();
    final first = tester.getTopLeft(find.text('Stock sold out'));
    final second = tester.getTopLeft(find.text('Customer not reachable.'));
    expect(first.dy, lessThan(second.dy));
    expect(find.text('08/06/2023 14:58'), findsOneWidget);
    expect(find.text('No Specified Tags'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
  });

  testWidgets('the summary stays together on a tall phone', (tester) async {
    await show(tester, Ok(_detail()));
    tester.view.physicalSize = const Size(412, 960);
    await tester.pumpAndSettle();
    final title = tester.getBottomLeft(find.text('View Order Details'));
    final order = tester.getTopLeft(find.text('CF0003034'));
    final address = tester.getBottomLeft(find.text('Sri Lanka'));
    final arrow = tester.getTopLeft(
      find.byTooltip(OrderDetailSheet.showRemarksLabel),
    );
    expect(order.dy - title.dy, inInclusiveRange(16, 40));
    expect(arrow.dy - address.dy, inInclusiveRange(12, 48));
  });

  testWidgets('a short swipe settles on history and reverses to the summary', (
    tester,
  ) async {
    await show(tester, Ok(_detail(remarks: _remarks)));
    final scroll = find.byKey(const Key('order-detail-scroll'));
    final top = tester.getTopLeft(scroll).dy;
    final title = find.text('View Order Details');
    final start = tester.getTopLeft(title).dy;
    final tabs = find.byType(TabBar);
    expect(
      tester.getTopLeft(tabs).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(scroll).dy),
    );
    await tester.drag(scroll, const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(tabs).dy, closeTo(top, 1));
    await tester.drag(scroll, const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, closeTo(start, 1));
  });

  testWidgets('switching tabs keeps the selected history at the top', (
    tester,
  ) async {
    await show(tester, Ok(_detail()));
    final scroll = find.byKey(const Key('order-detail-scroll'));
    await tester.drag(scroll, const Offset(0, -180));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Invoice History'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(TabBar)).dy,
      closeTo(tester.getTopLeft(scroll).dy, 1),
    );
    expect(find.text('Approved').hitTestable(), findsOneWidget);
  });

  testWidgets(
    'a fling from the summary stops at the tab bar before scrolling long remarks',
    (tester) async {
      await show(
        tester,
        Ok(_detail(remarks: [..._remarks, ..._remarks, ..._remarks])),
      );
      final scroll = find.byKey(const Key('order-detail-scroll'));
      await tester.fling(scroll, const Offset(0, -340), 3200);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(TabBar)).dy,
        closeTo(tester.getTopLeft(scroll).dy, 1),
      );
      await tester.drag(scroll, const Offset(0, -120));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(TabBar)).dy,
        lessThan(tester.getTopLeft(scroll).dy),
      );
    },
  );

  testWidgets('the last remark scrolls clear of the rounded bottom', (
    tester,
  ) async {
    await show(
      tester,
      Ok(_detail(remarks: [..._remarks, ..._remarks, ..._remarks])),
    );
    final scroll = find.byKey(const Key('order-detail-scroll'));
    await tester.tap(find.byTooltip(OrderDetailSheet.showRemarksLabel));
    await tester.pumpAndSettle();
    await tester.drag(scroll, const Offset(0, -3000));
    await tester.pumpAndSettle();
    final last = find.text('Read By').last;
    expect(last.hitTestable(), findsOneWidget);
    final bottom = tester.getBottomLeft(find.byType(Scaffold)).dy;
    expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(bottom - 32));
  });

  testWidgets('the double chevron scrolls the tab into view', (tester) async {
    await show(tester, Ok(_detail(remarks: _remarks)));
    final tab = find.text('General Remark');
    final before = tester.getTopLeft(tab).dy;
    await tester.tap(find.byTooltip(OrderDetailSheet.showRemarksLabel));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(tab).dy, lessThan(before));
    expect(tester.getTopLeft(tab).dy, lessThan(812));
  });

  testWidgets('tabs show only events for the selected history', (tester) async {
    await show(tester, Ok(_detail(remarks: _remarks)));
    await tester.tap(find.byTooltip(OrderDetailSheet.showRemarksLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Order History'));
    await tester.pumpAndSettle();
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('Stock sold out'), findsNothing);
    await tester.tap(find.text('Invoice History'));
    await tester.pumpAndSettle();
    expect(find.text('LKR 250'), findsOneWidget);
    expect(find.text('Collected'), findsNothing);
    await tester.tap(find.text('General Remark'));
    await tester.pumpAndSettle();
    expect(find.text('Stock sold out'), findsOneWidget);
  });

  testWidgets('no remarks shows the empty copy and the add button', (
    tester,
  ) async {
    await show(tester, Ok(_detail()));
    await tester.tap(find.byTooltip(OrderDetailSheet.showRemarksLabel));
    await tester.pumpAndSettle();
    expect(find.text('No remarks yet.'), findsOneWidget);
    expect(find.byTooltip(OrderDetailSheet.addRemarkLabel), findsOneWidget);
  });

  testWidgets('a load error shows the card and Retry reloads', (tester) async {
    await show(tester, const Err(NotFoundFailure()));
    expect(find.text("Can't load order."), findsOneWidget);

    when(() => repository.fetchOrder('CF0003034'))
        .thenAnswer((_) async => Ok(_detail()));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text("Can't load order."), findsNothing);
    expect(find.text('CF0003034'), findsOneWidget);
  });

  testWidgets('shows the skeleton while the order loads', (tester) async {
    final pending = Completer<Result<OrderDetail>>();
    when(() => repository.fetchOrder('CF0003034'))
        .thenAnswer((_) => pending.future);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: BlocProvider(
          create: (_) => OrderDetailCubit(
            repository,
            orderId: 'CF0003034',
            author: 'Iphone Store',
          )..load(),
          child: const OrderDetailSheet(),
        ),
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Loading order'), findsOneWidget);
    pending.complete(Ok(_detail()));
    await tester.pumpAndSettle();
  });

  testWidgets('a blank remark is blocked and keeps focus', (tester) async {
    await show(tester, Ok(_detail()));
    await tester.ensureVisible(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('order-remark-field'));
    await tester.enterText(field, '   ');
    await tester.tap(find.byKey(const Key('order-remark-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Write a remark first.'), findsOneWidget);
    expect(tester.widget<TextField>(field).focusNode?.hasFocus, isTrue);
    verifyNever(() => repository.addRemark(any(), any()));
  });

  testWidgets('the field stops at 500 characters', (tester) async {
    await show(tester, Ok(_detail()), composing: true);
    final field = find.byKey(const Key('order-remark-field'));
    await tester.enterText(field, 'a' * 501);
    await tester.pump();
    expect(tester.widget<TextField>(field).controller?.text, 'a' * 500);
  });

  testWidgets('adding a remark puts it on top and clears the field', (
    tester,
  ) async {
    await show(tester, Ok(_detail(remarks: _remarks)));
    await tester.ensureVisible(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('order-remark-field')),
      'Customer asked for evening delivery',
    );
    await tester.tap(find.byKey(const Key('order-remark-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('order-remark-field')), findsNothing);
    final added = find.text('Customer asked for evening delivery');
    expect(added, findsOneWidget);
    // Once in Merchant Details, once as the remark's author.
    expect(find.text('Iphone Store'), findsNWidgets(2));
    expect(find.text('09/06/2023 10:30'), findsOneWidget);
    expect(
      tester.getTopLeft(added).dy,
      lessThan(tester.getTopLeft(find.text('Stock sold out')).dy),
    );

    await tester.ensureVisible(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(OrderDetailSheet.addRemarkLabel));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('order-remark-field')))
          .controller
          ?.text,
      isEmpty,
    );
  });

  testWidgets('the form back chevron returns to the details', (tester) async {
    await show(tester, Ok(_detail()), composing: true);
    expect(find.text('Add remark'), findsWidgets);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order-remark-field')), findsNothing);
    expect(find.text('CF0003034'), findsOneWidget);
  });

  testWidgets('a failed add keeps the text and offers Retry', (tester) async {
    when(() => repository.addRemark(any(), any()))
        .thenAnswer((_) async => const Err(UnknownFailure()));
    await show(tester, Ok(_detail()), composing: true);
    await tester.enterText(find.byKey(const Key('order-remark-field')), 'Hi');
    await tester.tap(find.byKey(const Key('order-remark-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong. Try again.'), findsOneWidget);
    expect(find.text('Hi'), findsOneWidget);

    when(() => repository.addRemark(any(), any()))
        .thenAnswer((call) async => Ok(call.positionalArguments[1] as Remark));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('order-remark-field')), findsNothing);
  });
}
