import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:istiqamati/core/config/support_config.dart';
import 'package:istiqamati/core/theme/app_theme.dart';
import 'package:istiqamati/core/widgets/istiqamati_logo.dart';
import 'package:istiqamati/l10n/app_localizations.dart';

/// Store-safe "About & Support Istiqamati" page honoring flavor rules in
/// [SupportConfig] (`github` / `fdroid` vs `playStore` / `appStore`).
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Safe no-op if no browser is installed.
    }
  }

  Future<void> _copyAddress(
    BuildContext context,
    String address,
    AppLocalizations l10n,
  ) async {
    await Clipboard.setData(ClipboardData(text: address));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.supportAddressCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final colors = context.appColors;
    final showExternalSupport = SupportConfig.allowExternalSupport;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routeSupport),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: cs.outlineVariant),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Centered Brand Lockup + Version above the Privacy Pledge
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Column(
                children: [
                  const IstiqamatiBrandLockup(
                    direction: Axis.vertical,
                    emblemSize: 64,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      borderRadius: AppRadii.fullAll,
                      border: Border.all(color: cs.outlineVariant),
                    ),
                    child: Text(
                      l10n.settingsVersionLicense(
                        SupportConfig.appVersion,
                        SupportConfig.licenseName,
                      ),
                      style: AppTheme.tabular(
                        Theme.of(context).textTheme.labelSmall!.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Philosophy / Privacy card
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: AppRadii.lgAll,
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.verified_user_rounded,
                      color: cs.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.supportPhilosophyTitle,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(color: cs.onPrimaryContainer),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.supportPhilosophyBody,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: cs.onPrimaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Project & Transparency Links
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.xs,
                bottom: AppSpacing.sm,
              ),
              child: Text(
                l10n.supportLinksTitle,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
              ),
            ),
            Material(
              color: cs.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.lgAll,
                side: BorderSide(color: cs.outlineVariant),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.code_rounded, color: cs.primary),
                    title: Text(l10n.supportGithubLabel),
                    subtitle: const Text(SupportConfig.repositoryUrl),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _launchExternal(SupportConfig.repositoryUrl),
                  ),
                  Divider(height: 1, color: cs.outlineVariant),
                  ListTile(
                    leading: Icon(Icons.public_rounded, color: cs.primary),
                    title: Text(l10n.supportWebsiteLabel),
                    subtitle: const Text(SupportConfig.websiteUrl),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => _launchExternal(SupportConfig.websiteUrl),
                  ),
                  Divider(height: 1, color: cs.outlineVariant),
                  ListTile(
                    leading: Icon(Icons.article_outlined, color: cs.primary),
                    title: Text(l10n.supportLicensesLabel),
                    subtitle: Text(
                      l10n.settingsVersionLicense(
                        SupportConfig.appVersion,
                        SupportConfig.licenseName,
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showLicensePage(
                      context: context,
                      applicationName: l10n.appTitle,
                      applicationVersion: SupportConfig.appVersion,
                      applicationIcon: const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: IstiqamatiEmblem(size: 48),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Discreet Voluntary Support section (flavor-gated)
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: cs.surface,
                borderRadius: AppRadii.lgAll,
                border: Border.all(
                  color: showExternalSupport
                      ? cs.secondary.withValues(alpha: 0.55)
                      : cs.outlineVariant,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.volunteer_activism_outlined,
                        color: cs.secondary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.supportVoluntaryTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    showExternalSupport
                        ? l10n.supportVoluntaryBody
                        : l10n.supportStoreSafeNote,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  if (showExternalSupport) ...[
                    const SizedBox(height: AppSpacing.md),
                    for (final wallet in SupportConfig.walletAddresses) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainer,
                          borderRadius: AppRadii.mdAll,
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${wallet.label} (${wallet.network})',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: cs.onSurfaceVariant),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    wallet.address,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.tabular(
                                      Theme.of(context).textTheme.bodySmall!,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () =>
                                  _copyAddress(context, wallet.address, l10n),
                              child: Text(l10n.commonCopy),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    FilledButton.icon(
                      onPressed: () =>
                          _launchExternal(SupportConfig.externalSupportUrl),
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: Text(l10n.supportExternalLinkButton),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
