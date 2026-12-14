import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_vendor/core/constants/app_colors.dart';
import 'package:cospace_vendor/core/theme/app_theme.dart';

void main() {
  test('AppTheme returns light and dark themes with expected colors', () {
    final light = AppTheme.lightTheme;
    final dark = AppTheme.darkTheme;

    expect(light.colorScheme.primary, AppColors.lightPrimary);
    expect(dark.colorScheme.primary, AppColors.darkPrimary);
  });
}
