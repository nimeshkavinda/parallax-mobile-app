import 'package:equatable/equatable.dart';

import 'app_config.dart';

/// Outcome of reading the app config: loaded, or missing some keys.
///
/// Sealed, so a `switch` in `main` must handle both cases.
sealed class ConfigResult extends Equatable {
  /// Base constructor for the two cases.
  const ConfigResult();
}

/// Every key had a value.
final class ConfigLoaded extends ConfigResult {
  /// Wraps the validated [config].
  const ConfigLoaded(this.config);

  /// The validated config.
  final AppConfig config;

  @override
  List<Object?> get props => [config];
}

/// One or more keys were empty, so the app cannot start.
final class ConfigMissing extends ConfigResult {
  /// Lists the empty [keys].
  const ConfigMissing(this.keys);

  /// Names of the empty keys, for example `MOCK_BASE_URL`.
  final List<String> keys;

  @override
  List<Object?> get props => [keys];
}
