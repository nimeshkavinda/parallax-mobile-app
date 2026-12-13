/// Device history and the signed-in notification bell.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_routes.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/result/result.dart';
import '../cubit/notifications_cubit.dart';
import '../data/notifications_repository.dart';

/// Opens the inbox and announces the unread count once.
class NotificationBell extends StatelessWidget {
  /// Creates the app bar action.
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    final unread = context.select(
      (NotificationsCubit cubit) => switch (cubit.state) {
        Ok(:final value) => value.unread,
        Err() => 0,
      },
    );
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s2),
      child: IconButton(
        tooltip: unread == 0
            ? 'Notifications'
            : 'Notifications, $unread unread',
        onPressed: () => context.push(AppRoutes.notifications),
        icon: ExcludeSemantics(
          child: Badge.count(
            count: unread,
            isLabelVisible: unread > 0,
            child: Icon(
              Icons.notifications_none,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Lists the latest order changes on this device.
class NotificationsScreen extends StatefulWidget {
  /// Creates the signed-in inbox.
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().refresh(markRead: true);
  }

  @override
  Widget build(BuildContext context) {
    final local = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), centerTitle: true),
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, Result<Inbox>>(
          builder: (context, state) => switch (state) {
            Err(:final failure) => Center(
              child: Text(failureMessage(failure, thing: 'notifications')),
            ),
            Ok(:final value) when value.updates.isEmpty => const Center(
              child: Text('No status updates yet.'),
            ),
            Ok(:final value) => ListView.separated(
              itemCount: value.updates.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final update = value.updates[index];
                final time = update.time.toLocal();
                return ListTile(
                  title: Text(update.push.body),
                  subtitle: Text(
                    '${local.formatMediumDate(time)} · ${TimeOfDay.fromDateTime(time).format(context)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      context.push(AppRoutes.orderDetail(update.push.orderId)),
                );
              },
            ),
          },
        ),
      ),
    );
  }
}
