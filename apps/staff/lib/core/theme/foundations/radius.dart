import '../../utils/screen_extensions.dart';
import '../tokens/radius_tokens.dart';

/// T-shirt border-radius tokens. For custom values use `N.radius`.
class AppRadius {
  AppRadius._();

  static double get xSm => RadiusTokens.xSm.radius;
  static double get sm => RadiusTokens.sm.radius;
  static double get md => RadiusTokens.md.radius;
  static double get lg => RadiusTokens.lg.radius;
  static double get xl => RadiusTokens.xl.radius;
  static double get xxl => RadiusTokens.xxl.radius;
  static double get xxxl => RadiusTokens.xxxl.radius;
}
