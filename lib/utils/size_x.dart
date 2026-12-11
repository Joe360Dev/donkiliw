import 'package:flutter/widgets.dart';

/// Sizing based on the screen, ported from ProQuote's SizeX.
///
/// Everything derives from [unit]: 1% of the screen's shortest side. Two
/// changes from ProQuote:
///
///  * The shortest side is capped at [maxUnitSide]. Uncapped, an iPad
///    (820 pt) would get units twice a phone's and the whole UI would be
///    drawn twice as big; capped, phones are unchanged and tablets/desktop
///    get at most ~20% larger units — wide screens get more room instead.
///  * [font] does not multiply by the accessibility text scale: Text already
///    applies MediaQuery's textScaler to fontSize, so doing it here too
///    scaled text twice for users with larger text settings.
///
/// Rough guide on a 390 pt-wide phone: `space(5)` ≈ 20, `font(19)` ≈ 20.
/// Text sizes are fixed rather than screen-relative; see [font].
extension SizeX on BuildContext {
  /// Shortest side (pt) at which [unit] stops growing.
  static const double maxUnitSide = 480;

  /// Width at which content inside sheets/cards stops growing (Material 3's
  /// bottom-sheet width). See [layoutWidth].
  static const double maxLayoutWidth = 640;

  Size get screenSize => MediaQuery.sizeOf(this);
  Orientation get orientation => MediaQuery.orientationOf(this);

  /// Viewport width.
  double get vw => screenSize.width;

  /// Viewport height.
  double get vh => screenSize.height;

  /// Width for fractions like `layoutWidth * .3` used for fields inside
  /// sheets and cards: the screen width, capped at [maxLayoutWidth] so those
  /// fields still fit the 640 pt sheet on tablets.
  double get layoutWidth => vw < maxLayoutWidth ? vw : maxLayoutWidth;

  /// Base unit: 1% of the (capped) shortest screen side.
  double get unit {
    final side = screenSize.shortestSide;
    return (side < maxUnitSide ? side : maxUnitSide) / 100;
  }

  /// Shortest side (pt) from which a device counts as a tablet.
  static const double tabletMinSide = 600;

  /// Largest accessibility text scale the layouts are allowed to receive.
  /// Beyond this cap (1.15), fixed-size rows, buttons and cards start to
  /// overflow and text becomes excessively large on phones with display zoom.
  static const double maxUserTextScale = 1.15;

  /// Unit of the reference phone (390 pt wide) the font sizes were tuned on.
  static const double _referenceUnit = 3.9;

  bool get isTablet => screenSize.shortestSide >= tabletMinSide;

  /// The text scaler for the whole app: the user's accessibility setting
  /// clamped to [maxUserTextScale] so high display zoom doesn't break layouts.
  TextScaler get appTextScaler =>
      MediaQuery.textScalerOf(this).clamp(maxScaleFactor: maxUserTextScale);

  /// Font size: fixed, the same on every device.
  double font(double size) => size * _referenceUnit * 0.27;

  /// Spacing: padding, margins, gaps, widths and heights.
  double space(double x) => unit * x;

  /// Corner radius.
  double radius(double x) => unit * x;

  /// Icon size.
  double icon(double x) => unit * x;
}
