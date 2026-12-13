import 'package:equatable/equatable.dart';

/// A note on an order, written by the merchant or the courier.
final class Remark extends Equatable {
  /// Creates a remark. [tags] and [readBy] default to none.
  const Remark({
    required this.author,
    required this.text,
    required this.createdAt,
    this.tags = const [],
    this.readBy = 0,
  });

  /// Parses a remark from the order detail body.
  ///
  /// Throws [FormatException] when a field is missing, has the wrong type,
  /// or the date is not ISO 8601.
  factory Remark.fromJson(Map<String, Object?> json) => switch (json) {
    {
      'author': String author,
      'text': String text,
      'tags': List<Object?> tags,
      'readBy': int readBy,
      'createdAt': String createdAt,
    }
        when author.trim().isNotEmpty &&
            text.trim().isNotEmpty &&
            readBy >= 0 &&
            tags.every((tag) => tag is String) =>
      Remark(
        author: author,
        text: text,
        tags: List.unmodifiable(tags.cast<String>()),
        readBy: readBy,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('Invalid remark.'),
  };

  /// Who wrote it, for example the merchant's name.
  final String author;

  /// The remark itself.
  final String text;

  /// Labels on the remark. Empty shows the "No Specified Tags" chip.
  final List<String> tags;

  /// How many people have read it.
  final int readBy;

  /// When it was written.
  final DateTime createdAt;

  /// Returns the JSON shape [Remark.fromJson] reads, with the time in UTC.
  Map<String, Object?> toJson() => {
    'author': author,
    'text': text,
    'tags': tags,
    'readBy': readBy,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  @override
  List<Object> get props => [author, text, tags, readBy, createdAt];
}

/// Returns [remarks] sorted newest first. Remarks written at the same
/// moment keep their relative order.
List<Remark> newestFirst(Iterable<Remark> remarks) {
  final indexed = remarks.indexed.toList()
    ..sort((a, b) {
      final byTime = b.$2.createdAt.compareTo(a.$2.createdAt);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
  return List.unmodifiable(indexed.map((entry) => entry.$2));
}
