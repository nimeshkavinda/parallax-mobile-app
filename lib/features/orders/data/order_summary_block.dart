import 'package:equatable/equatable.dart';

/// One titled block in an order's summary timeline, such as
/// "Merchant Details" with its lines of text.
final class OrderSummaryBlock extends Equatable {
  /// Creates a block titled [title].
  const OrderSummaryBlock({required this.title, required this.lines});

  /// Parses a block from the order detail body.
  ///
  /// Throws [FormatException] when the title is missing or a line is not
  /// text.
  factory OrderSummaryBlock.fromJson(Map<String, Object?> json) =>
      switch (json) {
        {'title': String title, 'lines': List<Object?> lines}
            when title.trim().isNotEmpty &&
                lines.every((line) => line is String) =>
          OrderSummaryBlock(
            title: title,
            lines: List.unmodifiable(lines.cast<String>()),
          ),
        _ => throw const FormatException('Invalid summary block.'),
      };

  /// The block heading, for example "Customer Details".
  final String title;

  /// The block's lines, shown in order.
  final List<String> lines;

  /// Returns the JSON shape [OrderSummaryBlock.fromJson] reads.
  Map<String, Object?> toJson() => {'title': title, 'lines': lines};

  @override
  List<Object> get props => [title, lines];
}
