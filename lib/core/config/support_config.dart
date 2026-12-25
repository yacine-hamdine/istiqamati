/// Supported distribution flavors used to keep App Store & Play Store builds
/// strictly compliant with external donation / link policies.
enum DistributionFlavor {
  github,
  fdroid,
  playStore,
  appStore;

  static DistributionFlavor fromString(String value) {
    return switch (value.trim().toLowerCase()) {
      'fdroid' || 'f-droid' => DistributionFlavor.fdroid,
      'playstore' || 'play' => DistributionFlavor.playStore,
      'appstore' || 'ios' => DistributionFlavor.appStore,
      _ => DistributionFlavor.github,
    };
  }
}

/// Optional copyable wallet address shown only on direct open-source flavors
/// (`github` / `fdroid`). Replace placeholder values before public release.
class SupportWalletAddress {
  const SupportWalletAddress({
    required this.label,
    required this.network,
    required this.address,
  });

  final String label;
  final String network;
  final String address;
}

/// Centralized, store-safe configuration for the About & Voluntary Support
/// screen. Toggle via `--dart-define=FLAVOR=playstore` (or `appstore`,
/// `fdroid`, `github`).
abstract final class SupportConfig {
  static const String rawFlavor = String.fromEnvironment(
    'FLAVOR',
    defaultValue: 'github',
  );

  static DistributionFlavor get currentFlavor =>
      DistributionFlavor.fromString(rawFlavor);

  /// External donation links & wallet addresses are enabled strictly on direct
  /// open-source distributions (`github` / `fdroid`) and hidden on store builds
  /// (`playStore` / `appStore`).
  static bool allowExternalSupportFor(DistributionFlavor flavor) {
    return flavor == DistributionFlavor.github ||
        flavor == DistributionFlavor.fdroid;
  }

  static bool get allowExternalSupport =>
      allowExternalSupportFor(currentFlavor);

  static const String appVersion = '1.0.0';
  static const String licenseName = 'GPLv3';
  static const String repositoryUrl = 'https://github.com/istiqamati/istiqamati';
  static const String websiteUrl = 'https://istiqamati.org';
  static const String externalSupportUrl = 'https://istiqamati.org/support';

  /// Replace with real maintainer addresses prior to publishing direct builds.
  static const List<SupportWalletAddress> walletAddresses =
      <SupportWalletAddress>[
        SupportWalletAddress(
          label: 'USDT',
          network: 'TRC20',
          address: 'TReplaceWithYourVerifiedUsdtTrc20Address',
        ),
        SupportWalletAddress(
          label: 'USDC',
          network: 'Polygon',
          address: '0xReplaceWithYourVerifiedUsdcPolygonAddress',
        ),
      ];
}
