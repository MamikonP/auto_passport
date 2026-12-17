import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../core/di/locator.dart';
import '../../../core/enums/proof_classification.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/record_detail_controller.dart';
import '../widgets/record_facility_card.dart';
import '../widgets/record_investment_card.dart';

@RoutePage()
class RecordDetailView extends StatelessWidget {
  final String recordId;
  final String? vehicleId;
  final RecordDetailController? controller;

  const RecordDetailView({
    super.key,
    required this.recordId,
    this.vehicleId,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final activeController = controller ?? Locator.recordDetailController;
    final l10n = AppLocalizations.of(context)!;

    return Observer(
      builder: (_) {
        final breakdown = activeController.getRecordDetail(
          recordId,
          vehicleId: vehicleId,
        );
        final record = breakdown.record;

        Future<void> handleDelete() async {
          final confirmed = await AppConfirmationDialog.show(
            context: context,
            title: l10n.deleteServiceRecordTitle,
            message: l10n.deleteRecordLongMessage(record.title),
            confirmText: l10n.deleteRecordConfirmButton,
            cancelText: l10n.cancel,
            isDestructive: true,
            icon: Icons.delete_outline_rounded,
          );

          if (confirmed && context.mounted) {
            activeController.deleteRecord(record.id, vehicleId: vehicleId);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.serviceRecordDeletedToast),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 2),
              ),
            );
            context.router.maybePop();
          }
        }

        return Scaffold(
          backgroundColor: AppColors.darkBackground,
          appBar: AppBar(
            backgroundColor: AppColors.darkBackground,
            elevation: 0,
            leading: IconButton(
              onPressed: () => context.router.maybePop(),
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 14,
                color: AppColors.primaryLight,
              ),
            ),
            centerTitle: true,
            title: Text(
              l10n.serviceBreakdownTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  context.router.push(
                    ManualEntryFormRoute(record: record, vehicleId: vehicleId),
                  );
                },
                child: Text(
                  l10n.edit,
                  style: const TextStyle(
                    color: AppColors.primaryLight,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Builder(
                      builder: (_) {
                        final isFormal =
                            record.proofClassification ==
                            ProofClassification.formalStoreReceipt;
                        final hasPhotoProof = record.proofImagePaths.any(
                          (p) => p.trim().isNotEmpty && File(p).existsSync(),
                        );
                        final badgeColor = isFormal
                            ? AppColors.verified
                            : AppColors.warning;
                        final badgeBg = isFormal
                            ? AppColors.verifiedBg
                            : AppColors.warningBg;
                        final badgeIcon = isFormal
                            ? Icons.receipt_long_rounded
                            : (hasPhotoProof
                                  ? Icons.verified_rounded
                                  : Icons.handyman_rounded);
                        final badgeLabel = isFormal
                            ? l10n.officialStoreReceiptBadge
                            : (hasPhotoProof
                                  ? l10n.photoVerifiedPartBadge
                                  : l10n.informalMasterProof.toUpperCase());
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: badgeColor, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(badgeIcon, size: 12, color: badgeColor),
                              const SizedBox(width: 4),
                              Text(
                                badgeLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: badgeColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    _buildMetaPill(
                      icon: Icons.speed_rounded,
                      label: l10n.odometerValueBadge(
                        breakdown.formattedMileage,
                      ),
                    ),
                    _buildMetaPill(
                      icon: Icons.calendar_today_rounded,
                      label: record.formattedDate,
                    ),
                    _buildMetaPill(
                      icon: Icons.category_outlined,
                      label:
                          Localizations.localeOf(context).languageCode == 'hy'
                          ? record.category.hyName
                          : record.category.enName,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  breakdown.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 18),
                RecordInvestmentCard(breakdown: breakdown),
                const SizedBox(height: 16),
                RecordFacilityCard(breakdown: breakdown),
                if (record.proofImagePaths.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildProofAttachmentsCard(context, record.proofImagePaths),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: BorderSide(
                        color: Colors.redAccent.withValues(alpha: 0.4),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: Text(
                      l10n.deleteServiceRecordTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: handleDelete,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.darkBackground,
                border: Border(
                  top: BorderSide(color: AppColors.darkBorder, width: 1),
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: double.infinity,
                  minHeight: 50,
                ),
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: record.includeInDossier
                        ? AppColors.primary
                        : AppColors.darkSurfaceVariant,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    record.includeInDossier
                        ? Icons.check_circle_rounded
                        : Icons.description_outlined,
                    size: 18,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      record.includeInDossier
                          ? l10n.includedInResaleDossier
                          : l10n.includeInResaleDossier,
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onPressed: () {
                    final nextIncluded = !record.includeInDossier;
                    activeController.toggleIncludedInDossier(
                      recordId: record.id,
                      vehicleId: vehicleId,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          nextIncluded
                              ? l10n.verifiedAndLinkedToDossierToast
                              : l10n.excludedFromDossierToast,
                        ),
                        backgroundColor: nextIncluded
                            ? AppColors.verified
                            : AppColors.warning,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetaPill({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.darkSurfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textMuted),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProofAttachmentsCard(
    BuildContext context,
    List<String> proofImagePaths,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final existingImages = proofImagePaths
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty && File(p).existsSync())
        .toList();

    if (existingImages.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: AppDimensions.borderRadiusLarge,
        border: Border.all(color: AppColors.darkBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.proofAttachmentsLabel.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: existingImages.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final file = File(existingImages[index]);
                return GestureDetector(
                  onTap: () {
                    showDialog<void>(
                      context: context,
                      builder: (dialogContext) => Dialog(
                        backgroundColor: Colors.black,
                        insetPadding: const EdgeInsets.all(16),
                        child: Stack(
                          children: [
                            InteractiveViewer(
                              child: Image.file(file, fit: BoxFit.contain),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(),
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: Colors.black54,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      file,
                      width: 110,
                      height: 110,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
