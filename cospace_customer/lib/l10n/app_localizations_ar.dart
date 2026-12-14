// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'كوسبيس';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumber => 'رقم الهاتف';

  @override
  String get dontHaveAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get searchByVenueName => 'ابحث باسم المكان...';

  @override
  String get categories => 'التصنيفات';

  @override
  String get venues => 'الأماكن';

  @override
  String get venueDetails => 'تفاصيل المكان';

  @override
  String get rooms => 'الغرف';

  @override
  String get description => 'الوصف';

  @override
  String get location => 'الموقع';

  @override
  String get bookNow => 'احجز الآن';

  @override
  String get amountOfGuests => 'عدد الضيوف';

  @override
  String get reservationDate => 'تاريخ الحجز';

  @override
  String get availableTimeSlots => 'المواعيد المتاحة';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get bookingSuccess => 'تم تأكيد الحجز بنجاح!';

  @override
  String get bookingFailed => 'فشل الحجز. ربما تم حجز هذا الموعد.';

  @override
  String get slotAlreadyBooked => 'هذا الموعد محجوز بالفعل.';

  @override
  String get noResultsFound => 'لم يتم العثور على نتائج.';

  @override
  String get noVenuesAvailable => 'لا توجد أماكن متاحة في هذا التصنيف.';

  @override
  String get seats => 'كراسي';

  @override
  String get selected => 'محدد';

  @override
  String get available => 'متاح';

  @override
  String get booked => 'محجوز';

  @override
  String get lightMode => 'الوضع الفاتح';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get maxSeatsReached => 'الحد الأقصى 6 كراسي.';

  @override
  String get minSeatsReached => 'الحد الأدنى كرسي واحد.';

  @override
  String get loginRequired => 'يرجى تسجيل الدخول للمتابعة.';

  @override
  String get invalidCredentials => 'بريد إلكتروني أو كلمة مرور غير صحيحة.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب.';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get invalidPassword => 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.';

  @override
  String get invalidPhone => 'أدخل رقم هاتف صحيحًا.';

  @override
  String get emailAlreadyInUse => 'هذا البريد مسجّل بالفعل.';

  @override
  String get userDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get tooManyRequests => 'محاولات كثيرة. حاول مرة أخرى لاحقًا.';

  @override
  String get networkError => 'خطأ في الشبكة. تحقق من الاتصال.';

  @override
  String get authFailed => 'حدث خطأ. حاول مرة أخرى.';

  @override
  String get registrationSuccess => 'تم إنشاء الحساب بنجاح!';

  @override
  String get selectRoom => 'اختر غرفة';

  @override
  String get selectDate => 'اختر تاريخاً';

  @override
  String get selectTimeSlot => 'اختر موعداً';

  @override
  String get skip => 'تخطي';

  @override
  String get myBookings => 'حجوزاتي';

  @override
  String get noBookingsYet => 'لا توجد حجوزات حتى الآن';

  @override
  String get cancelBooking => 'إلغاء الحجز';

  @override
  String confirmCancelBooking(String venueName) {
    return 'هل أنت متأكد من رغبتك في إلغاء حجز $venueName؟';
  }

  @override
  String get back => 'رجوع';

  @override
  String get confirmCancel => 'تأكيد الإلغاء';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get cancelled => 'ملغي';

  @override
  String roomLabel(int number) {
    return 'غرفة $number';
  }

  @override
  String seatsCountLabel(int count) {
    return '$count مقاعد';
  }

  @override
  String get editBooking => 'تعديل الحجز';

  @override
  String get seatsGuestsLabel => 'عدد المقاعد / الضيوف';

  @override
  String get rescheduleBooking => 'تعديل موعد الحجز';

  @override
  String bookingDateLabel(String date) {
    return 'تاريخ الحجز: $date';
  }

  @override
  String get timeSlotLabel => 'الفترة الزمنية';

  @override
  String get confirmReschedule => 'تأكيد نقل الموعد';

  @override
  String get saveSeats => 'حفظ عدد المقاعد';

  @override
  String get bookingCancelledSuccess => 'تم إلغاء الحجز بنجاح';

  @override
  String get bookingCancelFailed => 'فشل إلغاء الحجز';

  @override
  String get seatsUpdatedSuccess => 'تم تعديل عدد المقاعد بنجاح';

  @override
  String get seatsUpdateFailed => 'فشل تعديل المقاعد';

  @override
  String get bookingRescheduledSuccess => 'تم تعديل ميعاد الحجز بنجاح';

  @override
  String get bookingRescheduleFailed => 'فشل تعديل الحجز';

  @override
  String get bookingsLoadFailed => 'فشل تحميل الحجوزات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get all => 'الكل';

  @override
  String get openInGoogleMaps => 'فتح في خرائط جوجل';

  @override
  String get getDirections => 'الاتجاهات';

  @override
  String get unableToOpenMaps => 'تعذر فتح خرائط جوجل';
}
