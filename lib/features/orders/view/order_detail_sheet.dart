/// The order detail sheet: one order's summary timeline, its General
/// Remark tab, and the form that adds a remark.
///
/// The `/orders/:orderId` route shows it as a full-height modal over the
/// order list and provides its `OrderDetailCubit`. The add-remark form
/// replaces the sheet's content instead of opening a second modal.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_radii.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../dashboard/view/dashboard_error_card.dart';
import '../cubit/order_detail_cubit.dart';
import '../cubit/order_detail_state.dart';
import '../cubit/remark_validators.dart';
import '../data/order_detail.dart';
import '../data/order_status.dart';
import '../data/remark.dart';

/// The detail sheet's content, inset over the scrim as a white card.
///
/// Reads [OrderDetailCubit] from the route. Owns the remark field's text,
/// so the text survives a trip back to the details and clears only once a
/// remark is added.
class OrderDetailSheet extends StatefulWidget {
  /// Creates the sheet.
  const OrderDetailSheet({super.key});

  /// Semantic label and tooltip of the close button.
  static const String closeLabel = 'Close';

  /// Semantic label and tooltip of the button that opens the add form.
  static const String addRemarkLabel = 'Add remark';

  /// Semantic label and tooltip of the double chevron.
  static const String showRemarksLabel = 'Show remarks';

  @override
  State<OrderDetailSheet> createState() => _OrderDetailSheetState();
}

class _OrderDetailSheetState extends State<OrderDetailSheet> {
  final _remark = TextEditingController();
  final _remarkFocus = FocusNode();
  final _tabsKey = GlobalKey();

  @override
  void dispose() {
    _remark.dispose();
    _remarkFocus.dispose();
    super.dispose();
  }

  void _showTabs() {
    final target = _tabsKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _submit() async {
    final cubit = context.read<OrderDetailCubit>();
    await cubit.addRemark(_remark.text);
    if (!mounted) return;
    if (cubit.state case OrderDetailLoaded(remarkError: _?)) {
      _remarkFocus.requestFocus();
    }
  }

  void _onChange(BuildContext context, OrderDetailState state) {
    if (state is! OrderDetailLoaded) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    if (state.addFailure case final failure?) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(failureMessage(failure)),
          action: SnackBarAction(label: 'Retry', onPressed: _submit),
        ),
      );
    }
  }

  void _onAdded(BuildContext context, OrderDetailState state) {
    _remark.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showTabs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<OrderDetailCubit>();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: ClipRRect(
        borderRadius: AppRadii.lg,
        // A messenger of its own keeps snackbars inside the sheet.
        child: ScaffoldMessenger(
          child: Scaffold(
            backgroundColor: theme.colorScheme.surface,
            body: MultiBlocListener(
              listeners: [
                BlocListener<OrderDetailCubit, OrderDetailState>(
                  listenWhen: (previous, current) =>
                      current is OrderDetailLoaded &&
                      (previous is! OrderDetailLoaded ||
                          previous.addFailure != current.addFailure),
                  listener: _onChange,
                ),
                BlocListener<OrderDetailCubit, OrderDetailState>(
                  listenWhen: (previous, current) =>
                      previous is OrderDetailLoaded &&
                      current is OrderDetailLoaded &&
                      current.addedCount > previous.addedCount,
                  listener: _onAdded,
                ),
              ],
              child: BlocBuilder<OrderDetailCubit, OrderDetailState>(
                builder: (context, state) => switch (state) {
                  OrderDetailLoading() => const _SheetFrame(
                    child: _DetailSkeleton(),
                  ),
                  OrderDetailFailure(:final failure) => _SheetFrame(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      child: DashboardErrorCard(
                        thing: 'order',
                        failure: failure,
                        onRetry: cubit.load,
                      ),
                    ),
                  ),
                  OrderDetailLoaded(composing: true, :final remarkError) =>
                    _SheetFrame(
                      title: 'Add remark',
                      onBack: cubit.stopComposing,
                      child: _AddRemarkForm(
                        controller: _remark,
                        focusNode: _remarkFocus,
                        error: remarkError,
                        onChanged: cubit.remarkChanged,
                        onSubmit: _submit,
                      ),
                    ),
                  OrderDetailLoaded(:final detail) => _SheetFrame(
                    child: _DetailBody(
                      detail: detail,
                      tabsKey: _tabsKey,
                      onShowTabs: _showTabs,
                      onAdd: cubit.startComposing,
                    ),
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sheet's header row (an optional back chevron and title, then the
/// close X) above [child].
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.child, this.title, this.onBack});

  final Widget child;
  final String? title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
          child: Row(
            children: [
              if (onBack case final onBack?)
                IconButton(
                  key: const Key('order-detail-back'),
                  tooltip: 'Back',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: onBack,
                ),
              Expanded(
                child: Text(
                  title ?? '',
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                key: const Key('order-detail-close'),
                tooltip: OrderDetailSheet.closeLabel,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// The summary timeline, the double chevron and the General Remark tab.
class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.detail,
    required this.tabsKey,
    required this.onShowTabs,
    required this.onAdd,
  });

  final OrderDetail detail;
  final GlobalKey tabsKey;
  final VoidCallback onShowTabs;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final blocks = <Widget>[
      _OrderBlock(detail: detail),
      for (final block in detail.summary)
        _TextBlock(title: block.title, lines: block.lines),
    ];
    return ListView(
      key: const Key('order-detail-scroll'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s4,
        0,
        AppSpacing.s4,
        AppSpacing.s5,
      ),
      children: [
        for (final (index, block) in blocks.indexed)
          _TimelineEntry(last: index == blocks.length - 1, child: block),
        Center(
          child: IconButton(
            key: const Key('order-detail-show-remarks'),
            tooltip: OrderDetailSheet.showRemarksLabel,
            color: colors.accent,
            icon: const Icon(Icons.keyboard_double_arrow_down),
            onPressed: onShowTabs,
          ),
        ),
        DefaultTabController(
          key: tabsKey,
          length: 1,
          child: TabBar(
            indicatorColor: colors.accent,
            indicatorWeight: 3,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: theme.colorScheme.onSurface,
            labelStyle: theme.textTheme.bodyMedium,
            dividerColor: colors.scrim,
            tabs: const [Tab(text: 'General Remark')],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton(
            key: const Key('order-detail-add-remark'),
            tooltip: OrderDetailSheet.addRemarkLabel,
            color: colors.accent,
            icon: const Icon(Icons.add_circle_outline),
            onPressed: onAdd,
          ),
        ),
        if (detail.remarks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
            child: Text(
              'No remarks yet.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          for (final (index, remark) in detail.remarks.indexed)
            _TimelineEntry(
              last: index == detail.remarks.length - 1,
              child: _RemarkBlock(remark: remark),
            ),
      ],
    );
  }
}

/// One timeline row: a cyan dot with a line down to the next dot, then
/// [child].
class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.child, required this.last});

  final Widget child;
  final bool last;

  static const double _dot = 14;
  static const double _line = 2;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).extension<AppColors>()!.accent;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _dot,
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.s1),
                Container(
                  width: _dot,
                  height: _dot,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(width: _line, color: accent),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s4),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// The first summary block: receipt icon, ID and status chips, COD,
/// weight and creation time.
class _OrderBlock extends StatelessWidget {
  const _OrderBlock({required this.detail});

  final OrderDetail detail;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final chip = OrderStatus.of(detail.status).chip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s2,
      children: [
        Row(
          spacing: AppSpacing.s3,
          children: [
            Image.asset(
              'assets/images/icon-order-receipt.png',
              width: 40,
              height: 40,
              excludeFromSemantics: true,
            ),
            Expanded(
              child: Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s1,
                children: [
                  _Chip(
                    label: detail.id,
                    background: colors.chipNeutralBg,
                    ink: colors.chipNeutralInk,
                  ),
                  _Chip(
                    label: detail.status,
                    background: colors.chipBackground(chip),
                    ink: colors.chipInk(chip),
                  ),
                ],
              ),
            ),
          ],
        ),
        _TextBlock(
          lines: [
            'COD: ${_money(detail.cod)}',
            'Weight: ${detail.weight}',
            'Created on: ${_dateTime(detail.createdAt)}',
          ],
        ),
      ],
    );
  }
}

/// A titled block of text lines.
class _TextBlock extends StatelessWidget {
  const _TextBlock({required this.lines, this.title});

  final String? title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.extension<AppColors>()!.inkSecondary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s1,
      children: [
        if (title case final title?)
          Text(title, style: theme.textTheme.titleSmall),
        for (final line in lines)
          Text(line, style: theme.textTheme.bodyMedium?.copyWith(color: muted)),
      ],
    );
  }
}

/// One remark: author and time, the text, its tags and read count.
class _RemarkBlock extends StatelessWidget {
  const _RemarkBlock({required this.remark});

  final Remark remark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final caption = theme.textTheme.bodySmall?.copyWith(
      color: colors.inkSecondary,
    );
    final tags = remark.tags.isEmpty
        ? const ['No Specified Tags']
        : remark.tags;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s1,
      children: [
        Wrap(
          spacing: AppSpacing.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              remark.author,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(_dateTime(remark.createdAt), style: caption),
          ],
        ),
        Text(remark.text, style: theme.textTheme.bodyMedium),
        Wrap(
          spacing: AppSpacing.s2,
          runSpacing: AppSpacing.s1,
          children: [
            for (final tag in tags)
              Container(
                decoration: BoxDecoration(
                  color: colors.tagBg,
                  borderRadius: AppRadii.sm,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s2,
                  vertical: AppSpacing.s1,
                ),
                child: Text(
                  tag,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.tagInk,
                  ),
                ),
              ),
          ],
        ),
        Text('Read by ${remark.readBy}', style: caption),
      ],
    );
  }
}

/// A pill with [label] in [ink] on [background].
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.background,
    required this.ink,
  });

  final String label;
  final Color background;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s1,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: ink),
      ),
    );
  }
}

/// The add-remark form: a multiline field and the "Add remark" button.
class _AddRemarkForm extends StatelessWidget {
  const _AddRemarkForm({
    required this.controller,
    required this.focusNode,
    required this.error,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String? error;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s4),
      children: [
        TextField(
          key: const Key('order-remark-field'),
          controller: controller,
          focusNode: focusNode,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: remarkMaxLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: 'Write a remark',
            errorText: error,
          ),
        ),
        const SizedBox(height: AppSpacing.s5),
        GradientButton(
          key: const Key('order-remark-submit'),
          onPressed: onSubmit,
          child: const Text('Add remark'),
        ),
      ],
    );
  }
}

/// A grey placeholder in the shape of the summary while the order loads.
class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    final fill = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Semantics(
      label: 'Loading order',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          spacing: AppSpacing.s4,
          children: [
            for (final height in const [72.0, 96.0, 96.0])
              Container(
                height: height,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: AppRadii.sm,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Formats LKR as "Rs. 250.00".
String _money(num value) => 'Rs. ${value.toStringAsFixed(2)}';

/// Formats [time] in local time as dd/MM/yyyy HH:mm.
String _dateTime(DateTime time) {
  final local = time.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}
