import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_customer/core/storage/cache_helper.dart';
import 'package:cospace_customer/core/storage/local_keys.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit() : super(_loadInitialLocale());

  static Locale _loadInitialLocale() {
    final stored = CacheHelper.getString(AppLocalKeys.languageCode);
    return Locale(stored ?? 'en');
  }

  void switchToArabic() {
    CacheHelper.setString(AppLocalKeys.languageCode, 'ar');
    emit(const Locale('ar'));
  }

  void switchToEnglish() {
    CacheHelper.setString(AppLocalKeys.languageCode, 'en');
    emit(const Locale('en'));
  }

  void toggleLocale() {
    if (state.languageCode == 'ar') {
      switchToEnglish();
    } else {
      switchToArabic();
    }
  }

  bool get isArabic => state.languageCode == 'ar';
}
