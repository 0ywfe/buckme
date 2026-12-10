import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/buckme_logo.dart';

/// Splash (photo 7637): supplied background (`splash_screen_bg.png`) with the
/// official logo and wordmark centred.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const holdDuration = Duration(milliseconds: 1600);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Decode every brand image now, so Home appears without pop-in.
    BrandAssets.precache(context);
    Future<void>.delayed(SplashScreen.holdDuration, () {
      if (!mounted) return;
      SystemChrome.setSystemUIOverlayStyle(AppTheme.lightOverlay);
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.darkOverlay,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(BrandAssets.splashBackground, fit: BoxFit.cover),
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                const cream = Color(0xFFFFF8EE);
                return Align(
                  alignment: const Alignment(0, -0.1),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: w * 0.05),
                        child: BuckmeLogo(
                          height: w * 0.38 / BrandAssets.markAspect,
                          color: cream,
                        ),
                      ),
                      SizedBox(height: w * 0.065),
                      BuckmeWordmark(
                        height: w * 0.63 / BrandAssets.wordmarkAspect,
                        color: cream,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
