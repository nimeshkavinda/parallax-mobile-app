/// The order detail sheet: one order's summary timeline, its history
/// and remarks, and the form that adds a remark.
///
/// The `/orders/:orderId` route shows it as an inset modal over the
/// order list and provides its `OrderDetailCubit`. The add-remark form
/// replaces the sheet's content instead of opening a second modal.
library;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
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
import '../data/order_summary_block.dart';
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
  double? _dragStart;

  @override
  void initState() {
    super.initState();
    // A snackbar from the screen behind would show through the scrim.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    });
  }

  @override
  void dispose() {
    _remark.dispose();
    _remarkFocus.dispose();
    super.dispose();
  }

  bool _settlePages(ScrollNotification event) {
    if (event.depth != 0 || event.metrics.axis != Axis.vertical) return false;
    if (event is ScrollStartNotification) {
      _dragStart = event.metrics.pixels;
    }
    if (event is! ScrollEndNotification) return false;
    final start = _dragStart;
    _dragStart = null;
    final target = _tabsKey.currentContext;
    if (start == null || target == null) return false;
    final tabs = target.findRenderObject();
    if (tabs == null) return false;
    final top = RenderAbstractViewport.of(tabs)
        .getOffsetToReveal(tabs, 0)
        .offset;
    final position = Scrollable.of(target).position;
    // Let oversized summaries and long histories scroll within their page.
    final summaryEnd = (top - position.viewportDimension).clamp(0.0, top);
    final end = position.pixels;
    if (end <= summaryEnd || end == top || (start >= top && end >= top)) {
      return false;
    }
    final destination = end > start ? top : summaryEnd;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !tabs.attached || position.isScrollingNotifier.value) {
        return;
      }
      position.animateTo(
        destination,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
    return false;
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
                    child: NotificationListener<ScrollNotification>(
                      onNotification: _settlePages,
                      child: _DetailBody(
                        detail: detail,
                        tabsKey: _tabsKey,
                        onShowTabs: _showTabs,
                        onAdd: cubit.startComposing,
                      ),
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
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s4),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// The summary timeline, the double chevron and the history tabs.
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
    final blocks = <Widget>[
      _OrderBlock(detail: detail),
      for (final block in detail.summary)
        _TextBlock(title: block.title, lines: block.lines),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = BoxConstraints(minHeight: constraints.maxHeight);
        return SingleChildScrollView(
          key: const Key('order-detail-scroll'),
          child: Column(
            children: [
              Container(
                constraints: viewport,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
                child: Column(
                  children: [
                    Text(
                      'View Order Details',
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.s5),
                    for (final (index, block) in blocks.indexed)
                      _TimelineEntry(
                        first: index == 0,
                        last: index == blocks.length - 1,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.s4),
                          child: block,
                        ),
                      ),
                    IconButton(
                      key: const Key('order-detail-show-remarks'),
                      tooltip: OrderDetailSheet.showRemarksLabel,
                      icon: const Icon(Icons.keyboard_double_arrow_down),
                      onPressed: onShowTabs,
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                key: tabsKey,
                constraints: viewport,
                child: _History(
                  detail: detail,
                  onAdd: onAdd,
                  onShowTabs: onShowTabs,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _History extends StatefulWidget {
  const _History({
    required this.detail,
    required this.onAdd,
    required this.onShowTabs,
  });
  final VoidCallback onShowTabs;
  final OrderDetail detail;
  final VoidCallback onAdd;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  int _selected = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.extension<AppColors>()!;
    final detail = widget.detail;
    final events = _selected == 0 ? detail.orderHistory : detail.invoiceHistory;
    return Column(
      children: [
        DefaultTabController(
          initialIndex: 2,
          length: 3,
          child: TabBar(
            onTap: (index) {
              setState(() => _selected = index);
              widget.onShowTabs();
            },
            indicatorColor: colors.accent,
            indicatorWeight: 3,
            labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
            labelColor: theme.colorScheme.onSurface,
            labelStyle: theme.textTheme.bodySmall,
            dividerColor: Colors.transparent,
            tabs: const [
              Tab(text: 'Order History'),
              Tab(text: 'Invoice History'),
              Tab(text: 'General Remark'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
          child: Column(
            children: [
              if (_selected == 2) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    key: const Key('order-detail-add-remark'),
                    tooltip: OrderDetailSheet.addRemarkLabel,
                    color: colors.accent,
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: widget.onAdd,
                  ),
                ),
                if (detail.remarks.isEmpty)
                  const Text('No remarks yet.')
                else
                  for (final (index, remark) in detail.remarks.indexed)
                    _TimelineEntry(
                      first: index == 0,
                      last: index == detail.remarks.length - 1,
                      child: _RemarkBlock(remark: remark),
                    ),
              ] else ...[
                const SizedBox(height: AppSpacing.s6),
                if (events.isEmpty)
                  _TimelineEntry(
                    last: true,
                    child: _TextBlock(
                      title: _selected == 0
                          ? detail.status
                          : 'Invoice history unavailable',
                      lines: [detail.id, 'COD: ${_money(detail.cod)}'],
                    ),
                  ),
                for (final (index, event) in events.indexed)
                  _TimelineEntry(
                    first: index == 0,
                    last: index == events.length - 1,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.s5),
                      child: _HistoryEvent(event: event),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HistoryEvent extends StatelessWidget {
  const _HistoryEvent({required this.event});
  final OrderSummaryBlock event;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TextBlock(title: event.title, lines: event.lines.take(1).toList()),
        if (event.lines.length > 1)
          Row(
            children: [
              Icon(
                Icons.account_circle,
                size: AppSpacing.s6,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.s2),
              Expanded(child: _TextBlock(lines: event.lines.skip(1).toList())),
            ],
          ),
      ],
    );
  }
}

/// One timeline row: a cyan dot with a line down to the next dot, then
/// [child].
class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.child,
    required this.last,
    this.first = true,
  });

  final Widget child;
  final bool last;
  final bool first;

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
                SizedBox(
                  height: AppSpacing.s1,
                  width: _line,
                  child: first ? null : ColoredBox(color: accent),
                ),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s3,
      children: [
        Image.asset(
          'assets/images/icon-order-receipt.png',
          width: 64,
          height: 64,
          excludeFromSemantics: true,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s3,
            children: [
              Wrap(
                spacing: AppSpacing.s1,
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
              _TextBlock(
                lines: [
                  'COD: ${_money(detail.cod)}',
                  'Weight: ${detail.weight}',
                  'Created on: ${_dateTime(detail.createdAt)}',
                ],
              ),
            ],
          ),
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
          Text(line, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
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
    Widget field(String name, Widget value) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Text(name, style: theme.textTheme.bodySmall)),
        const Text(':  '),
        Expanded(flex: 3, child: value),
      ],
    );
    final tags = remark.tags.isEmpty
        ? const ['No Specified Tags']
        : remark.tags;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s1,
      children: [
        field('Remarked By', Text(remark.author)),
        field('Remark', Text(remark.text)),
        field(
          'Tags',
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
        ),
        field('Remark Date', Text(_dateTime(remark.createdAt))),
        field('Read By', Text('${remark.readBy}')),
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
        horizontal: AppSpacing.s2,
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
        child: ListView(
          children: [
            for (final height in const [72.0, 96.0, 96.0])
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.s4),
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
