import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../cubit/export_cubit.dart';
import '../cubit/export_state.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

/// Downloads the displayed list and reports progress on this route.
class ExportButton extends StatelessWidget {
  /// Creates the order list header action.
  const ExportButton({super.key, required this.showMessage});

  /// Shows export feedback ahead of any outstanding refresh error.
  final void Function(BuildContext, ExportState, SnackBar) showMessage;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersCubit>();
    final download = context.read<ExportCubit>();
    void save() {
      if (orders.state case OrdersLoaded(:final orders)) {
        download.save(orders);
      }
    }

    return BlocConsumer<ExportCubit, ExportState>(
      listener: (context, state) {
        final list = orders.state;
        final message = switch (state) {
          ExportIdle() => null,
          ExportSaving() => const SnackBar(
            persist: true,
            content: Text('Saving orders...'),
          ),
          ExportSaved(:final file) => SnackBar(
            content: Text('Orders saved to Downloads as ${file.name}.'),
            action: SnackBarAction(label: 'Open', onPressed: download.open),
          ),
          ExportFailure(:final failure) => SnackBar(
            content: Text(failureMessage(failure)),
            action:
                failure is MissingViewerFailure ||
                    list is! OrdersLoaded ||
                    list.orders.isEmpty
                ? null
                : SnackBarAction(label: 'Retry', onPressed: save),
          ),
        };
        if (message != null) showMessage(context, state, message);
      },
      builder: (context, state) {
        final list = orders.state;
        final enabled =
            list is OrdersLoaded &&
            list.orders.isNotEmpty &&
            state is! ExportSaving;
        return IconButton(
          tooltip: 'Download orders as Excel',
          onPressed: enabled ? save : null,
          icon: Image.asset(
            'assets/images/icon-download.png',
            semanticLabel: 'Download orders as Excel',
            width: 24,
            height: 24,
            color: enabled ? null : Theme.of(context).disabledColor,
          ),
        );
      },
    );
  }
}
