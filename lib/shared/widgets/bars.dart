import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/models.dart';
import 'avatar.dart';
import 'buckme_logo.dart';

/// Home header: logo on the left, overlapping family avatars on the right.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.members,
    this.onAvatarsTap,
    this.tierLabel,
    this.onLogoTap,
  });

  final List<FamilyMember> members;
  final VoidCallback? onAvatarsTap;

  /// Shown as a navy pill in the middle (Premium only).
  final String? tierLabel;

  /// Demo: switches between account levels.
  final VoidCallback? onLogoTap;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return _BarSurface(
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: SizedBox(
          height: AppDimens.headerHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onLogoTap,
                  child: const BuckmeLogo(height: 27, color: AppColors.primary),
                ),
                const Spacer(),
                if (tierLabel != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                      border: Border.all(
                        color: AppColors.primaryDark,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      tierLabel!,
                      style: AppTypography.body.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (tierLabel != null) const Spacer(),
                GestureDetector(
                  onTap: onAvatarsTap,
                  child: AvatarStack(members: members),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Detail screens bar: purple chevron + centred purple title.
class AppNavBar extends StatelessWidget {
  const AppNavBar({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return _BarSurface(
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: SizedBox(
          height: AppDimens.navBarHeight,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(title, style: AppTypography.navTitle),
              Positioned(
                left: 4,
                top: 0,
                bottom: 0,
                child: IconButton(
                  onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 22,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarSurface extends StatelessWidget {
  const _BarSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.header,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: child,
    );
  }
}
