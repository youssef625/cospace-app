import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract final class AppSizes {
  static const double designWidth = 393;
  static const double designHeight = 852;

  static double get p4 => 4.w;
  static double get p8 => 8.w;
  static double get p12 => 12.w;
  static double get p16 => 16.w;
  static double get p20 => 20.w;
  static double get p24 => 24.w;
  static double get p32 => 32.w;

  static double get v4 => 4.h;
  static double get v8 => 8.h;
  static double get v12 => 12.h;
  static double get v16 => 16.h;
  static double get v20 => 20.h;
  static double get v24 => 24.h;
  static double get v32 => 32.h;
  static double get v48 => 48.h;

  static double get r8 => 8.r;
  static double get r12 => 12.r;
  static double get r16 => 16.r;
  static double get r24 => 24.r;
  static double get r50 => 50.r;

  static double get iconSmall => 16.w;
  static double get iconMedium => 24.w;
  static double get iconLarge => 32.w;

  static double get buttonHeight => 48.h;
  static double get buttonHeightSmall => 36.h;
}
