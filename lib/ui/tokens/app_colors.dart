import 'package:flutter/widgets.dart';
import 'package:lextari/ui/tokens/app_tokens.dart';

/// The Botanical Glass palette.
///
/// Forest and moss carry the brand, cream and paper carry the page, and lime
/// is the living accent. Legacy names remain so existing screens keep
/// compiling while they move to semantic roles.
class AppColors {
  AppColors._();

  static const Color forest = Color(0xFF0F3D2E);
  static const Color moss = Color(0xFF2F7A5A);
  static const Color leaf = Color(0xFF5FA777);
  static const Color lime = Color(0xFFC7F0A3);
  static const Color cream = Color(0xFFF7F2E7);
  static const Color paper = Color(0xFFFFFDF7);
  static const Color olive = Color(0xFF678A50);
  static const Color mist = Color(0xFFE6F0E7);
  static const Color ink = Color(0xFF12241C);
  static const Color slate = Color(0xFF52665B);
  static const Color sky = Color(0xFF8CC8D9);
  static const Color sun = Color(0xFFF2C14E);
  static const Color soil = Color(0xFF6B4F3A);
  static const Color success = Color(0xFF4F9D69);
  static const Color warning = Color(0xFFE6A23C);
  static const Color danger = Color(0xFFD7645B);

  static const Color lightGreenBg = mist;
  static const Color mediumGreen = moss;
  static const Color darkGreenText = forest;
  static const Color deepGreen = forest;
  static const Color redAlert = danger;
  static const Color redDark = Color(0xFF9E3F3A);
  static const Color redAccent = danger;
  static const Color googleRed = Color(0xFFEA4335);
  static const Color yellowAlert = warning;
  static const Color chartCyan = sky;
  static const Color chartPurple = Color(0xFF7C6AA6);
  static const Color chartMagenta = Color(0xFFB85C7A);
  static const Color chartGreen = success;
  static const Color chartBlue = Color(0xFF5B8FB9);
  static const Color offWhite = cream;
  static const Color offBlack = ink;
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color blackSoft = Color(0xFF0B0B0B);
  static const Color blackRaised = Color(0xFF121212);
  static const Color blackHigh = Color(0xFF1A1A1A);
  static const Color blackHighest = Color(0xFF242424);
  static const Color transparent = Color(0x00000000);
  static const Color darkCharcoal = forest;
  static const Color textDark = Color(0xFF2E4A3D);
  static const Color textGrey = slate;
  static const Color darkGrey = Color(0xFF3C5246);
  static const Color mediumGrey = Color(0xFF6C7F73);
  static const Color greyLighter = Color(0xFFDCE6DC);
  static const Color watermarkGrey = Color(0xFFA8A8A8);
  static const Color cardFillLight = Color(0xFFF0F6E8);
  static const Color cardBackground = Color(0xFFFDFBF4);
  static const Color navBarBackground = Color(0xFFFCFAF2);
  static const Color switchBackground = Color(0xFFE8EFE4);
  static const Color switchTrack = Color(0xFFB7C9BA);
  static const Color gaugeGreen = success;
  static const Color gaugeOrange = warning;
  static const Color primary = moss;
  static const Color background = olive;
  static const Color surface = paper;
  static const Color text = ink;
  static const Color muted = slate;
<<<<<<< HEAD
  static const Color pageBackgroundLight = olive;
=======
  static const Color pageBackgroundLight = Color(0xFF93A883);
>>>>>>> 3580c9d (UI)
  static const Color pageBackgroundDark = blackHighest;
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardEdgeLight = Color(0xFF889184);

  static Color watermarkTint(Brightness brightness) {
    return brightness == Brightness.dark ? greyLighter : watermarkGrey;
  }

  static Color cardTint(Brightness brightness) {
<<<<<<< HEAD
    if (brightness == Brightness.dark) {
      return moss.withValues(alpha: AppOpacity.cardFill);
    }
    return cardFillLight.withValues(alpha: AppOpacity.cardFillLight);
=======
    if (brightness == Brightness.light) {
      return cardLight.withValues(alpha: AppOpacity.cardFillLight);
    }
    return moss.withValues(alpha: AppOpacity.cardFill);
>>>>>>> 3580c9d (UI)
  }

  /// The colour a botanical card reads as once its shadow and the page sit
  /// behind [cardTint].
  static Color cardSurface(Brightness brightness) {
    return brightness == Brightness.dark
        ? const Color(0xFF273E34)
<<<<<<< HEAD
        : Color.alphaBlend(cardTint(brightness), pageBackgroundLight);
=======
        : const Color(0xFFEDF4EA);
>>>>>>> 3580c9d (UI)
  }
}
