import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../l10n/app_localizations.dart';
import '../di/locator.dart';
import '../theme/app_colors.dart';

/// Compact gold PRO pill displayed in the top header of main navigation pages
/// whenever the user has an active AutoPassport Pro subscription.
class ProBadge extends StatelessWidget {
  final EdgeInsetsGeometry? margin;

  const ProBadge({super.key, this.margin});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Observer(
      builder: (_) {
        if (!Locator.billingController.isProSubscribed) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: margin,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: AppColors.proBadgeGradient,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            l10n.proBadge,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Colors.black,
              letterSpacing: 0.8,
            ),
          ),
        );
      },
    );
  }
}
