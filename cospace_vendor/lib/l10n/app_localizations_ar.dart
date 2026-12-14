// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'كوسبيس المالك';

  @override
  String get vendorDashboard => 'لوحة تحكم المالك';

  @override
  String get venuesTab => 'المساحات';

  @override
  String get categoriesTab => 'التصنيفات';

  @override
  String get bookingsTab => 'الحجوزات';

  @override
  String get notificationsTab => 'الإشعارات';

  @override
  String get categories => 'تصنيفات مساحات العمل';

  @override
  String get addCategory => 'إضافة تصنيف';

  @override
  String get categoryName => 'اسم التصنيف';

  @override
  String get enterCategoryName => 'أدخل اسم التصنيف';

  @override
  String get deleteCategory => 'حذف التصنيف';

  @override
  String get confirmDeleteCategory =>
      'هل أنت متأكد من رغبتك في حذف هذا التصنيف؟';

  @override
  String get categoryAddedSuccess => 'تمت إضافة التصنيف بنجاح!';

  @override
  String get categoryDeletedSuccess => 'تم حذف التصنيف بنجاح!';

  @override
  String get noCategoriesYet => 'لا توجد تصنيفات مضافة حتى الآن.';

  @override
  String get addCategoryHint =>
      'أضف تصنيفات مثل غرف المذاكرة الهادئة، استوديوهات البودكاست، إلخ.';

  @override
  String get addVenue => 'إضافة مساحة عمل';

  @override
  String get registerVenue => 'تسجيل مساحة جديدة';

  @override
  String get venueName => 'اسم المكان';

  @override
  String get enterVenueName => 'أدخل اسم مساحة العمل';

  @override
  String get venueDescription => 'وصف المكان';

  @override
  String get enterVenueDescription => 'أدخل وصف المكان وتفاصيله';

  @override
  String get selectCategory => 'اختر التصنيف';

  @override
  String get selectCategoryPlaceholder => 'اختر تصنيف مساحة العمل';

  @override
  String get venueImage => 'صورة المكان';

  @override
  String get pickFromGallery => 'المعرض';

  @override
  String get takeFromCamera => 'الكاميرا';

  @override
  String get changeImage => 'تغيير الصورة';

  @override
  String get roomsCount => 'عدد الغرف / المكاتب';

  @override
  String get seatsPerRoomInfo => 'سعة الغرفة: حتى 6 كراسي';

  @override
  String get dailyTimeSlotsInfo =>
      '5 مواعيد يومية ثابتة: 09:00، 11:00، 13:00، 15:00، 17:00';

  @override
  String get gpsCoordinates => 'الموقع الجغرافي (GPS)';

  @override
  String get gpsAutoNotice =>
      'يتم سحب الإحداثيات تلقائياً عبر GPS الجهاز ويُمنع الإدخال اليدوي';

  @override
  String get captureLocation => 'التقاط موقع الـ GPS';

  @override
  String get fetchingLocation => 'جارٍ سحب إحداثيات الموقع...';

  @override
  String get locationCapturedSuccess => 'تم التقاط موقع الـ GPS بنجاح';

  @override
  String get locationError =>
      'فشل سحب الموقع. يرجى تفعيل خدمة الـ GPS ومنح الصلاحية.';

  @override
  String get saveVenue => 'حفظ مساحة العمل';

  @override
  String get venueAddedSuccess => 'تم تسجيل مساحة العمل بنجاح!';

  @override
  String get noVenuesYet => 'لا توجد مساحات عمل مسجلة حتى الآن.';

  @override
  String get addVenueHint =>
      'اضغط على الزر أدناه لتسجيل أول مساحة عمل مشتركة لك.';

  @override
  String get bookedRooms => 'الغرف والمواعيد المحجوزة';

  @override
  String get bookingDetails => 'تفاصيل الحجز';

  @override
  String roomNumber(int number) {
    return 'غرفة رقم #$number';
  }

  @override
  String seatsBooked(int count) {
    return '$count كراسي';
  }

  @override
  String get customer => 'العميل';

  @override
  String get date => 'التاريخ';

  @override
  String get time => 'الموعد';

  @override
  String get noBookingsYet => 'لا توجد حجوزات مسجلة حتى الآن.';

  @override
  String get filterByVenue => 'تصفية حسب مساحة العمل';

  @override
  String get allVenues => 'كافة المساحات';

  @override
  String get realTimeNotifications => 'إشعارات الحجز اللحظية';

  @override
  String get newBookingNotification => 'تنبيه بحجز جديد!';

  @override
  String newBookingMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return 'قام العميل $customer بحجز غرفة #$room في $venue بتاريخ $date الساعة $time';
  }

  @override
  String get noNotificationsYet => 'لا توجد إشعارات واردة حتى الآن.';

  @override
  String get markAllAsRead => 'تحديد الكل كمقروء';

  @override
  String get sendTestNotification => 'إرسال إشعار تجريبي';

  @override
  String get testNotificationSent => 'تم إرسال الإشعار التجريبي بنجاح!';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get error => 'حدث خطأ غير متوقع';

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
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get minRoomsValidation =>
      'يجب أن يحتوي المكان على غرفة واحدة على الأقل';

  @override
  String get pleaseSelectImage => 'يرجى التقاط أو اختيار صورة لمساحة العمل';

  @override
  String get pleaseCaptureGps =>
      'يرجى التقاط إحداثيات الموقع عبر الـ GPS قبل الحفظ';

  @override
  String get pleaseSelectCategory => 'يرجى اختيار تصنيف مساحة العمل';

  @override
  String get confirmDeleteVenue =>
      'هل أنت متأكد من رغبتك في حذف مساحة العمل هذه؟';

  @override
  String get editVenue => 'تعديل مساحة العمل';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get venueUpdatedSuccess => 'تم حفظ التعديلات بنجاح!';

  @override
  String get edit => 'تعديل';

  @override
  String get cancelled => 'ملغي';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get status => 'الحالة';

  @override
  String get close => 'إغلاق';

  @override
  String get openInGoogleMaps => 'فتح في خرائط جوجل';

  @override
  String get unableToOpenMaps => 'تعذر فتح خرائط جوجل';

  @override
  String get imageLoadError => 'تعذر تحميل الصورة المختارة';

  @override
  String get seatsPerRoom => 'عدد الكراسي في الغرفة (حد أقصى 6)';

  @override
  String get defaultCustomerName => 'عميل';

  @override
  String get notifBookingCreatedTitle => 'حجز جديد';

  @override
  String get notifBookingCancelledTitle => 'إلغاء حجز';

  @override
  String notifBookingCancelledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return 'قام $customer بإلغاء حجز غرفة رقم #$room في $venue يوم $date الساعة $time';
  }

  @override
  String get notifBookingRescheduledTitle => 'تعديل موعد الحجز';

  @override
  String notifBookingRescheduledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return 'قام $customer بنقل حجز غرفة رقم #$room في $venue إلى $date الساعة $time';
  }

  @override
  String notifBookingRescheduledDetailMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
    String oldDate,
    String oldTime,
  ) {
    return 'قام $customer بنقل حجز غرفة رقم #$room في $venue إلى $date الساعة $time (الموعد السابق: $oldDate $oldTime)';
  }

  @override
  String get notifSeatsUpdatedTitle => 'تعديل مقاعد الحجز';

  @override
  String notifSeatsUpdatedMessage(String customer, int room, String venue) {
    return 'قام $customer بتعديل عدد مقاعد غرفة رقم #$room في $venue';
  }

  @override
  String notifSeatsUpdatedDetailMessage(
    String customer,
    int room,
    String venue,
    int oldSeats,
    int newSeats,
  ) {
    return 'قام $customer بتعديل عدد مقاعد غرفة رقم #$room في $venue من $oldSeats إلى $newSeats';
  }

  @override
  String get categoryAlreadyExists => 'يوجد تصنيف بهذا الاسم بالفعل';
}
