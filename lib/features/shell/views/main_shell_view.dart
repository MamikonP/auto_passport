import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../../../core/di/locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_confirmation_dialog.dart';
import '../../../l10n/app_localizations.dart';
import '../../dossier/views/dossier_hub_view.dart';
import '../../garage/views/garage_manager_view.dart';
import '../../intake/views/intake_modal.dart';
import '../../settings/views/settings_view.dart';
import '../../timeline/views/timeline_feed_view.dart';
import '../controllers/shell_controller.dart';
import '../models/shell_navigation_model.dart';
import '../widgets/shell_bottom_nav_item.dart';

@RoutePage()
class MainShellView extends StatefulWidget {
  final ShellController? controller;

  const MainShellView({super.key, this.controller});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  DateTime? _lastBackPressedAt;

  void _handleBackPress(ShellController activeController) {
    if (activeController.showingGarage) {
      activeController.closeGarage();
      return;
    }

    if (activeController.currentIndex != 0) {
      activeController.setIndex(0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPressedAt != null &&
        now.difference(_lastBackPressedAt!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }

    _lastBackPressedAt = now;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.tapAgainToExitToast),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeController = widget.controller ?? Locator.shellController;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBackPress(activeController);
      },
      child: Observer(
        builder: (_) => Scaffold(
          backgroundColor: AppColors.darkBackground,
          body: IndexedStack(
            index: activeController.currentIndex,
            children: [
              activeController.showingGarage
                  ? GarageManagerView(
                      onVehicleSelected: () {
                        activeController.closeGarage();
                      },
                    )
                  : TimelineFeedView(
                      onOpenGarage: () {
                        activeController.openGarage();
                      },
                    ),
              const SizedBox.shrink(), // Scan tab triggers modal
              const DossierHubView(),
              const SettingsView(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: AppColors.darkSurface,
              border: Border(
                top: BorderSide(color: AppColors.darkBorder, width: 1),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ShellNavItem.defaultItems.map((item) {
                    return ShellBottomNavItem(
                      item: item,
                      isSelected: activeController.currentIndex == item.index,
                      onTap: () async {
                        if (item.isScanButton) {
                          if (!Locator.vehicleRepository.hasVehicles) {
                            final l10n = AppLocalizations.of(context)!;
                            final shouldAdd = await AppConfirmationDialog.show(
                              context: context,
                              title: l10n.noVehicleForLogTitle,
                              message: l10n.noVehicleForLogMessage,
                              confirmText: l10n.addVehicleToGarage,
                              cancelText: l10n.cancel,
                              icon: Icons.directions_car_rounded,
                            );
                            if (shouldAdd && context.mounted) {
                              context.router.push(AddNewVehicleRoute());
                            }
                            return;
                          }
                          IntakeModal.show(context);
                        } else {
                          activeController.setIndex(item.index);
                        }
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
