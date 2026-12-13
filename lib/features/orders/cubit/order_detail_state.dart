import 'package:equatable/equatable.dart';

import '../../../core/errors/app_failure.dart';
import '../data/order_detail.dart';

/// What the order detail sheet shows. Sealed, so the view handles each case.
sealed class OrderDetailState extends Equatable {
  /// Base constructor for the cases.
  const OrderDetailState();

  @override
  List<Object?> get props => [];
}

/// The order is loading.
final class OrderDetailLoading extends OrderDetailState {
  /// Creates the loading state.
  const OrderDetailLoading();
}

/// The order could not be loaded.
final class OrderDetailFailure extends OrderDetailState {
  /// Records [failure] for the retry card.
  const OrderDetailFailure(this.failure);

  /// Why the load failed.
  final AppFailure failure;

  @override
  List<Object> get props => [failure];
}

/// The order is shown, either as details or as the add-remark form.
final class OrderDetailLoaded extends OrderDetailState {
  /// Creates the loaded state for [detail].
  const OrderDetailLoaded(
    this.detail, {
    this.composing = false,
    this.remarkError,
    this.addFailure,
    this.addedCount = 0,
  });

  /// The order, remarks newest first.
  final OrderDetail detail;

  /// Whether the add-remark form replaces the details.
  final bool composing;

  /// Validation copy under the remark field, or null.
  final String? remarkError;

  /// Why the last add failed, or null.
  final AppFailure? addFailure;

  /// Remarks added while the sheet is open. The view clears the field and
  /// scrolls to the remarks each time it grows.
  final int addedCount;

  /// Returns a copy with the given fields replaced. [remarkError] and
  /// [addFailure] are always replaced, so leaving them out clears them.
  OrderDetailLoaded copyWith({
    OrderDetail? detail,
    bool? composing,
    String? remarkError,
    AppFailure? addFailure,
    int? addedCount,
  }) => OrderDetailLoaded(
    detail ?? this.detail,
    composing: composing ?? this.composing,
    remarkError: remarkError,
    addFailure: addFailure,
    addedCount: addedCount ?? this.addedCount,
  );

  @override
  List<Object?> get props => [
    detail,
    composing,
    remarkError,
    addFailure,
    addedCount,
  ];
}
