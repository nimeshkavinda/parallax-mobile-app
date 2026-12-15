import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_failure.dart';
import '../../../core/result/result.dart';
import 'order.dart';
import 'order_detail.dart';
import 'remark.dart';

/// Reads live status names keyed by mock order ID.
typedef StatusReader = Future<Map<String, String>> Function(List<String> ids);

/// Loads the mock orders and applies live status changes before filtering.
///
/// Also holds the remarks the merchant adds during this app run. They join
/// the mock remarks of their order on every later [fetchOrder] and are lost
/// on restart.
///
/// Remembers the newest status it has seen for each order, from a live read
/// or a push, so a live read that fails (for example while the network
/// comes back after the app resumes) never rolls an order back to its mock
/// status.
class OrdersRepository {
  /// Uses Firestore unless a [readStatuses] source is supplied.
  OrdersRepository({
    required ApiClient apiClient,
    StatusReader readStatuses = _readStatuses,
    this._firebaseReady,
  }) : _api = apiClient,
       _reader = readStatuses;

  final Future<Result<void>> Function()? _firebaseReady;
  final ApiClient _api;
  final StatusReader _reader;
  final Map<String, List<Remark>> _added = {};
  final Map<String, String> _known = {};

  /// Returns rows in mock order. Live status failures leave the mock usable.
  Future<Result<List<Order>>> fetchOrders() async {
    try {
      final response = await _api.get('/orders');
      if (response.data case {'orders': List<Object?> rows}) {
        final orders = <Order>[];
        final ids = <String>{};
        for (final row in rows) {
          if (row is! Map<String, Object?>) throw const FormatException();
          final order = Order.fromJson(row);
          if (!ids.add(order.id)) throw const FormatException();
          orders.add(order);
        }
        if (orders.isEmpty) return const Ok([]);
        final statuses = await _liveStatuses(ids.toList());
        return Ok([
          for (final order in orders)
            if (statuses[order.id] case final status?)
              Order(id: order.id, status: status)
            else
              order,
        ]);
      }
      return const Err(UnknownFailure());
    } on DioException catch (error) {
      return Err(failureFromDio(error));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  /// Returns the detail of order [id] with its live status and the remarks
  /// added in this app run, remarks newest first.
  ///
  /// A body for another order is a [NotFoundFailure], because the mock may
  /// answer an unknown path with its nearest example. A failed live status
  /// read keeps the mock status.
  Future<Result<OrderDetail>> fetchOrder(String id) async {
    try {
      final response = await _api.get('/orders/${Uri.encodeComponent(id)}');
      if (response.data case final Map<String, Object?> body) {
        final detail = OrderDetail.fromJson(body);
        if (detail.id != id) return const Err(NotFoundFailure());
        final statuses = await _liveStatuses([id]);
        return Ok(
          detail.copyWith(
            status: statuses[id],
            remarks: newestFirst([...detail.remarks, ...?_added[id]]),
          ),
        );
      }
      return const Err(UnknownFailure());
    } on DioException catch (error) {
      return Err(failureFromDio(error));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  /// Adds [remark] to order [orderId] for the rest of this app run.
  Future<Result<Remark>> addRemark(String orderId, Remark remark) async {
    (_added[orderId] ??= []).add(remark);
    return Ok(remark);
  }

  /// Records [status] for order [orderId] as received in a push, so the
  /// order shows it even when the next live read fails.
  void notePushedStatus(String orderId, String status) {
    if (status.trim().isEmpty) return;
    _known[orderId] = status;
  }

  /// Forgets the remarks added and the statuses seen in this app run, so the
  /// next merchant to sign in on this device never sees them. Called when the
  /// session ends.
  void clearSessionData() {
    _added.clear();
    _known.clear();
  }

  Future<Map<String, String>> _afterSignIn(List<String> ids) async {
    if (await _firebaseReady?.call() is Err) return _knownFor(ids);
    return _reader(ids);
  }

  Future<Map<String, String>> _liveStatuses(List<String> ids) async {
    try {
      final statuses = await _afterSignIn(ids)
          .timeout(const Duration(seconds: 5));
      _known.addAll(statuses);
      return statuses;
    } catch (error) {
      debugPrint(
        'Order status read failed (${error.runtimeType}). '
        'Using the last known statuses.',
      );
      return _knownFor(ids);
    }
  }

  Map<String, String> _knownFor(List<String> ids) => {
    for (final id in ids) id: ?_known[id],
  };

  static Future<Map<String, String>> _readStatuses(List<String> ids) async {
    final collection = FirebaseFirestore.instance.collection('orderStatus');
    final statuses = <String, String>{};
    // Firestore accepts at most 30 IDs per whereIn query.
    const batchSize = 30;
    for (var start = 0; start < ids.length; start += batchSize) {
      final batch = ids.skip(start).take(batchSize).toList();
      final snapshot = await collection
          .where(FieldPath.documentId, whereIn: batch)
          .get(const GetOptions(source: Source.server));
      for (final doc in snapshot.docs) {
        if (doc.data()['status'] case String name when name.trim().isNotEmpty) {
          statuses[doc.id] = name;
        } else {
          debugPrint('Ignoring an invalid order status.');
        }
      }
    }
    return statuses;
  }
}
