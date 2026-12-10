import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/models.dart';
import '../../shared/widgets/bars.dart';
import '../../shared/widgets/surfaces.dart';

/// Premium "Perks" (photos IMG_2407, IMG_2408): a dark brand tile per partner
/// with its discount underneath.
class PerksScreen extends StatelessWidget {
  const PerksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accounts = AppScope.of(context).accounts;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightOverlay,
      child: Scaffold(
        body: Column(
          children: [
            const AppNavBar(title: 'Perks'),
            Expanded(
              child: PatternBackground(
                child: ListenableBuilder(
                  listenable: accounts,
                  builder: (context, _) => ListView(
                    padding: EdgeInsets.fromLTRB(
                      AppDimens.screenPadding,
                      12,
                      AppDimens.screenPadding,
                      24 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      for (final perk in accounts.perks) ...[
                        _PerkCard(perk: perk),
                        const SizedBox(height: AppDimens.cardGap),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerkCard extends StatelessWidget {
  const _PerkCard({required this.perk});

  final Perk perk;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppDimens.radiusInner),
            child: AspectRatio(
              aspectRatio: 2.1,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A1420), Color(0xFF2B1530)],
                  ),
                ),
                child: Center(child: _BrandMark(brand: perk.brand)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.discount_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(perk.label, style: AppTypography.body)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Type-only stand-ins for the partner logos.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.brand});

  final String brand;

  @override
  Widget build(BuildContext context) {
    return switch (brand) {
      'Vice City Real Estate' => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.house_outlined, size: 44, color: Color(0xFFE8458C)),
          SizedBox(height: 4),
          Text(
            'VICE CITY',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          Text(
            'REAL ESTATE',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
      'Vice Vinyl' => ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4FC3F7),
            Color(0xFFFFFFFF),
            Color(0xFFFF7043),
            Color(0xFFE040FB),
          ],
        ).createShader(r),
        blendMode: BlendMode.srcIn,
        child: const Text(
          'VICE\nVINYL',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 34,
            height: 0.95,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
      _ => Text(
        brand.toLowerCase(),
        style: const TextStyle(
          color: Color(0xFFFF4F9A),
          fontSize: 34,
          fontWeight: FontWeight.w800,
        ),
      ),
    };
  }
}
