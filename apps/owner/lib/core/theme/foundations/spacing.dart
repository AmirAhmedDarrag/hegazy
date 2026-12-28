import '../../utils/screen_extensions.dart';
import '../tokens/spacing_tokens.dart';

/// Responsive spacing via [ScreenX.width]. Use in UI for padding/margin.
class AppSpacing {
  AppSpacing._();

  static double get xs => SpacingTokens.xs.width;
  static double get sm => SpacingTokens.sm.width;
  static double get md => SpacingTokens.md.width;
  static double get lg => SpacingTokens.lg.width;
  static double get xl => SpacingTokens.xl.width;
  static double get xxl => SpacingTokens.xxl.width;
  static double get xxxl => SpacingTokens.xxxl.width;
}
