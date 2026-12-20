import 'package:flutter/widgets.dart';
import 'package:lextari/ui/tokens/app_colors.dart';
import 'package:lextari/ui/tokens/app_tokens.dart';
import 'package:prism_ui/prism_ui.dart';

/// A translucent surface with a soft tint and gradient.
///
/// Every card in the app uses this surface so the Botanical Glass treatment
/// stays consistent between screens and between light and dark themes.
class GlassCard extends StatelessWidget {
  /// Creates a [GlassCard].
  const GlassCard({
    required this.child,
    super.key,
    this.padding = EdgeInsets.zero,
    this.borderRadius = AppRadii.card,
    this.tint,
    this.onTap,
    this.semanticLabel,
    this.shadows,
  });

  /// Content placed inside the card.
  final Widget child;

  /// Inner padding applied around [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius of the card.
  final double borderRadius;

  /// Optional colour overlay replacing the theme fill.
  final Color? tint;

  /// Makes the whole card tappable when set.
  final VoidCallback? onTap;

  /// Screen-reader label for the card.
  final String? semanticLabel;

  /// Overrides the theme's card shadow.
  final List<BoxShadow>? shadows;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final content = Padding(padding: padding, child: child);
    final fill = tint ?? _fillOf(scheme, dark: dark);
    final tinted = tint != null;
<<<<<<< HEAD
    final topBoost = tinted
        ? (dark ? 0.0 : AppOpacity.cardGradientLight)
        : 0.08;
    final bottomDrop = tinted
        ? (dark ? 0.0 : AppOpacity.cardGradientLight)
        : 0.10;
    final topAlpha = (fill.a + topBoost).clamp(0.0, 1.0);
    final bottomAlpha = (fill.a - bottomDrop).clamp(0.0, 1.0);
=======
    final topAlpha = tinted ? fill.a : (fill.a + 0.08).clamp(0.0, 1.0);
    final bottomAlpha = tinted ? fill.a : (fill.a - 0.10).clamp(0.0, 1.0);
>>>>>>> 3580c9d (UI)
    final surfaceGradient = dark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              fill.withValues(alpha: topAlpha),
              fill.withValues(alpha: bottomAlpha),
            ],
          )
        : LinearGradient(colors: [fill, fill]);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        gradient: surfaceGradient,
        borderRadius: radius,
        border: Border.all(color: _borderOf(scheme, dark: dark)),
      ),
      child: onTap == null
          ? content
          : PressSurface(
              fill: AppColors.transparent,
              shape: RoundedRectangleBorder(borderRadius: radius),
              onPressed: onTap,
              childFills: true,
              child: content,
            ),
    );
    final glass = ClipRRect(borderRadius: radius, child: surface);
    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        decoration: BoxDecoration(
          gradient: dark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.white.withValues(alpha: AppOpacity.whisper),
                    AppColors.transparent,
                  ],
                )
              : RadialGradient(
                  center: Alignment.topLeft,
                  radius: 0.9,
                  colors: [
                    AppColors.cardEdgeLight,
                    AppColors.cardEdgeLight.withValues(alpha: 0),
                  ],
                ),
          borderRadius: radius,
          boxShadow:
              shadows ?? (dark ? AppShadows.cardDark : AppShadows.cardLight),
        ),
        child: Stack(
          children: [
            glass,
            if (!dark)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0.0, 0.35, 0.55, 1.0],
                        colors: [
                          AppColors.white.withValues(alpha: 0.45),
                          AppColors.white.withValues(alpha: 0.12),
                          AppColors.transparent,
                          AppColors.white.withValues(alpha: 0.06),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Color _fillOf(ColorScheme scheme, {required bool dark}) {
    return dark
        ? scheme.surfaceContainer.withValues(alpha: AppOpacity.glassDark)
        : AppColors.cardLight.withValues(alpha: AppOpacity.cardFillLight);
  }

  static Color _borderOf(ColorScheme scheme, {required bool dark}) {
    return dark
        ? AppColors.white.withValues(alpha: AppOpacity.thumb)
        : AppColors.white.withValues(alpha: AppOpacity.faded);
  }
}
