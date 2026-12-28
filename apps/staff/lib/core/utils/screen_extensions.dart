import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive sizing extensions powered by [ScreenUtil].
///
/// ```dart
/// Container(
///   width: 100.width,
///   height: 50.height,
///   padding: EdgeInsets.all(16.radius),
///   child: Text('Hello', style: TextStyle(fontSize: 14.fontSize)),
/// )
/// ```
extension ScreenX on num {
  double get width => ScreenUtil().setWidth(toDouble());
  double get height => ScreenUtil().setHeight(toDouble());
  double get radius => ScreenUtil().radius(toDouble());
  double get fontSize => ScreenUtil().setSp(toDouble());
}
