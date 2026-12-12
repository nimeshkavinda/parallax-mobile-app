import 'package:equatable/equatable.dart';

/// The signed-in merchant's profile, as the mock returns it.
class Merchant extends Equatable {
  /// Creates a merchant.
  const Merchant({required this.id, required this.name, required this.email});

  /// Parses the mock's `merchant` object.
  ///
  /// Throws [FormatException] when a field is missing or has the wrong type.
  factory Merchant.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'id': final String id,
        'name': final String name,
        'email': final String email,
      } =>
        Merchant(id: id, name: name, email: email),
      _ => throw const FormatException('Merchant JSON has the wrong shape.'),
    };
  }

  /// Merchant id as the mock gives it, for example `MC-0002`.
  final String id;

  /// Display name, for example "Iphone Store". Shown in the drawer.
  final String name;

  /// Sign-in email address.
  final String email;

  /// Returns the JSON shape [Merchant.fromJson] reads.
  Map<String, Object?> toJson() => {'id': id, 'name': name, 'email': email};

  @override
  List<Object?> get props => [id, name, email];
}
