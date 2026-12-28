import '../../utils/screen_extensions.dart';
import '../tokens/typography_tokens.dart';

/// Responsive font size via [ScreenX.fontSize]. T-shirt names only.
class FontSize {
  FontSize._();

  static double get xs => TypographyTokens.xs.fontSize;
  static double get sm => TypographyTokens.sm.fontSize;
  static double get md => TypographyTokens.md.fontSize;
  static double get lg => TypographyTokens.lg.fontSize;
  static double get xl => TypographyTokens.xl.fontSize;
  static double get xxl => TypographyTokens.xxl.fontSize;
  static double get xxxl => TypographyTokens.xxxl.fontSize;
}
