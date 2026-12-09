import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

abstract final class LegalUrls {
  static const String privacyPolicy =
      'https://mamikonp.github.io/autopassport-legal/privacy-policy.html';
  static const String termsOfUse =
      'https://mamikonp.github.io/autopassport-legal/terms.html';

  static Future<void> open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.couldNotOpenLinkToast),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
