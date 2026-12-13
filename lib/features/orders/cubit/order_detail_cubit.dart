import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../data/orders_repository.dart';
import '../data/remark.dart';
import 'order_detail_state.dart';
import 'remark_validators.dart';

/// Loads one order for the detail sheet and adds the merchant's remarks.
///
/// Provided by the `/orders/:orderId` route and closed with the sheet.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  /// Creates the Cubit for [orderId]. [author] signs added remarks.
  /// [composing] opens the add-remark form once the order loads. [clock]
  /// stamps added remarks and defaults to the current time.
  OrderDetailCubit(
    this._repository, {
    required this.orderId,
    required this.author,
    this._composing = false,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const OrderDetailLoading());

  final OrdersRepository _repository;
  final DateTime Function() _clock;
  bool _composing;
  bool _adding = false;

  /// The order this sheet shows.
  final String orderId;

  /// The signed-in merchant's name, used as the remark author.
  final String author;

  /// Loads the order, showing the loading state first. Also used by Retry.
  Future<void> load() async {
    emit(const OrderDetailLoading());
    final result = await _repository.fetchOrder(orderId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => OrderDetailLoaded(value, composing: _composing),
      Err(:final failure) => OrderDetailFailure(failure),
    });
  }

  /// Shows the add-remark form in place of the details.
  void startComposing() => _setComposing(true);

  /// Returns from the add-remark form to the details.
  void stopComposing() => _setComposing(false);

  void _setComposing(bool value) {
    _composing = value;
    if (state case final OrderDetailLoaded loaded) {
      emit(loaded.copyWith(composing: value));
    }
  }

  /// Adds [text] as a remark when it is valid, else shows why not.
  ///
  /// On success the remark joins the list newest first and the form closes.
  Future<void> addRemark(String text) async {
    final current = state;
    if (current is! OrderDetailLoaded || _adding) return;
    final error = validateRemark(text);
    if (error != null) {
      emit(current.copyWith(remarkError: error));
      return;
    }
    _adding = true;
    // Clear an earlier failure, so a repeat failure still shows a message.
    if (current.addFailure != null) emit(current.copyWith());
    final remark = Remark(
      author: author,
      text: text.trim(),
      createdAt: _clock(),
    );
    final result = await _repository.addRemark(orderId, remark);
    _adding = false;
    if (isClosed) return;
    if (state case final OrderDetailLoaded latest) {
      switch (result) {
        case Ok(:final value):
          _composing = false;
          emit(
            latest.copyWith(
              detail: latest.detail.copyWith(
                remarks: newestFirst([value, ...latest.detail.remarks]),
              ),
              composing: false,
              addedCount: latest.addedCount + 1,
            ),
          );
        case Err(:final failure):
          emit(latest.copyWith(addFailure: failure));
      }
    }
  }

  /// Validates [text] again as the merchant types, once a submit has shown
  /// an error, so the error goes away when the text becomes valid.
  void remarkChanged(String text) {
    if (state case final OrderDetailLoaded loaded
        when loaded.remarkError != null) {
      emit(loaded.copyWith(remarkError: validateRemark(text)));
    }
  }
}
