import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/result/result.dart';
import '../data/tracking_repository.dart';

/// State for one visit to Track order.
sealed class TrackingState extends Equatable {
  const TrackingState();
}

/// The screen has not yet asked for its order.
final class TrackingInitial extends TrackingState {
  @override
  List<Object> get props => [];
}

/// Waiting for the mock or Android configuration.
final class TrackingLoading extends TrackingState {
  @override
  List<Object> get props => [];
}

/// The card can display route details even without a configured map.
final class TrackingLoaded extends TrackingState {
  /// Carries the selected order and the native map capability.
  const TrackingLoaded(this.details);

  /// Order and route for the card.
  final TrackingDetails details;

  @override
  List<Object> get props => [details];
}

/// A failed request that the merchant can retry.
final class TrackingFailed extends TrackingState {
  /// Stores the reason for the error card.
  const TrackingFailed(this.failure);

  /// Failure returned by the repository.
  final AppFailure failure;

  @override
  List<Object> get props => [failure];
}

/// Loads the selected parcel for the lifetime of its tracking screen.
class TrackingCubit extends Cubit<TrackingState> {
  /// Uses the list status when available.
  TrackingCubit(this._repository, this._id, {this.status})
    : super(TrackingInitial());

  final TrackingRepository _repository;
  final String _id;

  /// Status after applying the live order overlay.
  final String? status;

  /// Loads the mock path and checks the key only for orders with routes.
  Future<void> load() async {
    emit(TrackingLoading());
    final result = await _repository.fetch(_id, status: status);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(TrackingLoaded(value));
      case Err(:final failure):
        emit(TrackingFailed(failure));
    }
  }
}
