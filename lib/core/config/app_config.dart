/// App configuration read from `--dart-define-from-file`.
///
/// The values come from a gitignored `config/dev.json`. A committed
/// `config/dev.example.json` shows the keys.
library;

import 'package:equatable/equatable.dart';

import 'config_result.dart';

/// Validated app configuration, available to the tree through a
/// `RepositoryProvider<AppConfig>`.
class AppConfig extends Equatable {
  /// Creates a config. Use [parseConfig] to build one from raw values.
  const AppConfig({required this.mockBaseUrl, required this.merchantBrandName});

  /// Key for the Postman Mock Server base URL.
  static const String mockBaseUrlKey = 'MOCK_BASE_URL';

  /// Key for the merchant name shown in the brand slot.
  static const String merchantBrandNameKey = 'MERCHANT_BRAND_NAME';

  /// Base URL of the Postman Mock Server, used by the API client.
  final String mockBaseUrl;

  /// Merchant display name shown as the wordmark in the brand slot.
  final String merchantBrandName;

  /// Reads the compile-time defines and validates them.
  ///
  /// The reads use `const String.fromEnvironment` with literal keys, because
  /// non-const reads are not reliable in AOT builds.
  static ConfigResult fromEnvironment() => parseConfig(
    baseUrl: const String.fromEnvironment(mockBaseUrlKey),
    brandName: const String.fromEnvironment(merchantBrandNameKey),
  );

  @override
  List<Object?> get props => [mockBaseUrl, merchantBrandName];
}

/// Validates raw config values. Pure, so it is unit tested without defines.
///
/// Returns [ConfigLoaded] for an HTTP(S) URL and a nonblank brand name, else
/// [ConfigMissing] listing the invalid keys in a stable order.
ConfigResult parseConfig({required String baseUrl, required String brandName}) {
  final url = Uri.tryParse(baseUrl.trim());
  final missing = <String>[
    if (url == null ||
        url.host.isEmpty ||
        (url.scheme != 'https' && url.scheme != 'http'))
      AppConfig.mockBaseUrlKey,
    if (brandName.trim().isEmpty) AppConfig.merchantBrandNameKey,
  ];
  if (missing.isNotEmpty) return ConfigMissing(missing);
  return ConfigLoaded(
    AppConfig(mockBaseUrl: baseUrl.trim(), merchantBrandName: brandName.trim()),
  );
}
