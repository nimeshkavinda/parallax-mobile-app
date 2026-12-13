import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/push/status_update.dart';
import '../../../core/result/result.dart';
import '../data/notifications_repository.dart';

/// Shares the signed-in merchant's inbox across routes.
class NotificationsCubit extends Cubit<Result<Inbox>> {
  /// Starts with no merchant data.
  NotificationsCubit(this._repository) : super(_empty);

  static const _empty = Ok<Inbox>((updates: [], unread: 0));
  final NotificationsRepository _repository;
  String? _merchant;

  /// Drops the old merchant's rows before loading the next session.
  Future<void> setMerchant(String? merchant) async {
    _merchant = merchant;
    if (state != _empty) emit(_empty);
    await refresh();
  }

  /// Includes deliveries saved by the background handler.
  Future<void> refresh({bool markRead = false}) async {
    final merchant = _merchant;
    if (merchant == null) return;
    final result = await _repository.load(merchant, markRead: markRead);
    if (!isClosed && merchant == _merchant) emit(result);
  }

  /// A launch tap can arrive before the session is restored.
  Future<void> receive(StatusUpdate update) async {
    final result = await _repository.save(update);
    if (!isClosed && update.push.merchantId == _merchant) emit(result);
  }
}
