import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/dio_failure.dart';
import '../../../core/result/result.dart';
import '../../orders/data/order.dart';
import 'parcel_route.dart';

/// The selected order and its optional mock route.
typedef TrackingDetails = ({Order order, ParcelRoute? route, bool hasMapsKey});

/// Reads simulated routes from the same collection as the order list.
class TrackingRepository {
  /// Uses the signed-in mock client.
  TrackingRepository(this._api);

  final ApiClient _api;

  /// Checks Android configuration without bringing the key into Dart.
  Future<bool> _hasMapsKey() async {
    try {
      return await const MethodChannel('parallax/maps')
              .invokeMethod<bool>('hasKey') ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Keeps the live status from the list when opened through the row menu.
  Future<Result<TrackingDetails>> fetch(String id, {String? status}) async {
    try {
      final response = await _api.get('/orders');
      if (response.data case {'orders': List<Object?> rows}) {
        for (final row in rows) {
          if (row is! Map<String, Object?> || row['id'] != id) continue;
          final order = Order.fromJson(row);
          final route = switch (row['route']) {
            null => null,
            Map<String, Object?> json => ParcelRoute.fromJson(json),
            _ => throw const FormatException(),
          };
          return Ok((
            order: status == null ? order : Order(id: id, status: status),
            route: route,
            hasMapsKey: route != null && await _hasMapsKey(),
          ));
        }
        return const Err(NotFoundFailure());
      }
      return const Err(UnknownFailure());
    } on DioException catch (error) {
      return Err(failureFromDio(error));
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }
}
