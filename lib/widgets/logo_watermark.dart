import 'package:lextari/ui/ui.dart';
import 'package:lextari/widgets/lextari_logo.dart';

/// Non-interactive brand watermark painted behind page content.
class LogoWatermark extends StatelessWidget {
  /// Creates a [LogoWatermark].
  const LogoWatermark({super.key});

  static const double _sizeFactor = 0.7;

  @override
  Widget build(BuildContext context) {
    final dark = context.colorScheme.brightness == Brightness.dark;
    final tint = AppColors.watermarkTint(context.colorScheme.brightness)
        .withValues(
          alpha: dark ? AppOpacity.whisper : AppOpacity.watermarkLight,
        );
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Center(
          child: FractionallySizedBox(
            widthFactor: _sizeFactor,
            heightFactor: _sizeFactor,
            child: FittedBox(
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
                child: const LextariLogo(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
