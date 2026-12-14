# Co-Working Space & Meeting Room Reservation — Vendor App (تطبيق المالك)

مشروع Flutter مخصص لأصحاب مساحات العمل المشتركة (**Vendors**) لإدارة تصنيفات مساحات العمل، تسجيل وإضافة أماكن جديدة مع التقاط الموقع الجغرافي تلقائياً عبر الـ GPS، واستقبال إشعارات فورية واستعراض الغرف المحجوزة ومواعيدها، مبني باستخدام بنية **MVVM + Cubit** مع دعم كامل لـ **Light Mode** و **Dark Mode**، ثنائية اللغة (**AR/EN**)، والاستماع اللحظي للحجوزات (**Real-time Booking Listener**)، والاعتماد الصارم على مبادئ **OOP** و **SOLID** و **Clean Code**.

📌 **ملاحظة هامة:** هذا الملف هو المصدر الأساسي والمرجع الأول الدائم لكافة معايير تطبيق **Vendor App**، البنية المعمارية، تقسيم المجلدات، القواعد الإلزامية، والتكامل المشترك في قاعدة بيانات Firestore مع تطبيق **Customer App**.

---

## 📑 نظرة عامة (Overview)

يتيح تطبيق **Co-Working Vendor App** لأصحاب مساحات العمل الدخول مباشرة بدون مصادقة، إضافة وحذف تصنيفات مساحات العمل، تسجيل مساحة عمل جديدة بصورة (من الكاميرا أو المعرض) وإحداثيات GPS تلقائية، استعراض أماكن الغرف المحجوزة ومواعيدها، واستقبال إشعار فوري عند قيام أي عميل بالحجز، ويشمل الدليل الأقسام التالية:
1. **📋 معلومات ومتطلبات المشروع (Vendor App Requirements)**
2. **🚀 البدء السريع وأوامر التشغيل**
3. **📦 المكتبات والأدوات الإلزامية (Mandatory Stack Wrappers)**
4. **🏗️ بنية المشروع (MVVM Folder Structure)**
5. **📖 شرح البنية المعمارية ومنطق الإشعارات اللحظية (Real-time MVVM)**
6. **🧱 قواعد الكود النظيف ومبادئ OOP & SOLID (Clean Code Rules)**
7. **🎨 نظام الثيمات والألوان والخطوط (Theming System)**
8. **📱 التكيف مع الشاشات (Responsive Design - 393×852)**
9. **🌍 اللغات ومحاذاة RTL المنطقية (i18n & RTL Alignment)**
10. **🔒 قواعد الصلاحيات وإدارة الموارد (Permissions & Lifecycle Rules)**
11. **🔀 إدارة Git وسيناريو الاختبار النهائي**

---

## 📋 1. معلومات ومتطلبات المشروع (Vendor App)

* **اسم المشروع:** `coworking_vendor_app` (Co-Working Space & Meeting Room Reservation - Vendor App)
* **الإصدار:** `1.0.0+1`
* **Flutter SDK:** `^3.5.3`
* **البنية المعمارية:** `MVVM (Model-View-ViewModel)`
* **إدارة الحالة:** `flutter_bloc (Cubit + Equatable)`
* **المصادقة (Authentication):** **لا يتطلب تسجيل دخول أو إنشاء حساب** (Vendor App does NOT require authentication — الدخول مباشر).

### المتطلبات الوظيفية الأساسية (Core Business Rules)
1. **إدارة تصنيفات مساحات العمل (Manage Workspace Categories):**
   * يمكن للـ Vendor إضافة تصنيفات جديدة (مثل: `Silent Study Rooms`, `Podcast Studios`, `Executive Conference Rooms`) أو حذف تصنيفات قائمة.
2. **إضافة وتسجيل مساحة عمل جديدة (Add / Register Co-Working Space Venue):**
   * يربط الـ Vendor المكان بتصنيف محدد (`categoryId`)، ويدخل البيانات التالية:
     * **الاسم (`Name`)** والوصف (**`Description`**).
     * **صورة المكان (`Image`):** اختيار صورة من ذاكرة الجهاز (`Gallery`) أو التقاطها مباشرة بالكاميرا (`Camera`).
     * **عدد الغرف/المكاتب (`Number of Meeting Rooms / Workstations`):** متغير من مكان لآخر حسب إدخال المالك (`roomsCount >= 1`).
     * **عدد الكراسي في كل غرفة (`Number of Seats at each room`):** بحد أقصى **`6` كراسي** (`Max 6 seats`).
     * **المواعيد اليومية المتاحة للحجز (`Time Slots per day`):** ثابتة (5 مواعيد يومياً: `'09:00'`, `'11:00'`, `'13:00'`, `'15:00'`, `'17:00'`).
3. **التقاط الموقع الجغرافي تلقائياً (Automatic Geolocation Capture):**
   * **يُمنع إدخال العنوان يدوياً**؛ يقوم التطبيق بطلب صلاحية الموقع (`Location Permission`) وسحب إحداثيات الـ GPS (`latitude`, `longitude`) تلقائياً من الجهاز وحفظها مع بيانات المكان.
4. **استعراض الغرف المحجوزة (View Booked Meeting Rooms & Slots):**
   * يعرض التطبيق للـ Vendor قائمة أو مخططاً يوضح الغرف المحجوزة في أماكنه، وتفاصيل كل حجز (اسم المكان، رقم الغرفة، عدد الكراسي، التاريخ، والموعد المحجوز).
5. **الإشعار اللحظي عند الحجز (Real-time Booking Notification):**
   * يستقبل الـ Vendor إشعاراً محلياً فورياً (`Local Notification`) بمجرد قيام أي عميل بإتمام حجز غرفة/مكتب من تطبيق الـ Customer.

---

## 🚀 2. البدء السريع وأوامر التشغيل

```bash
# استنساخ المشروع
git clone <vendor-repository-url>

# الانتقال إلى مجلد المشروع
cd cospace_vendor

# تثبيت الحزم
flutter pub get

# ربط المشروع بنفس مشروع Firebase الخاص بتطبيق العميل
flutterfire configure --project=cospacecustomer

# توليد ملفات الترجمة (AR/EN)
flutter gen-l10n

# فحص جودة الكود والاختبارات
flutter analyze
flutter test

# تشغيل التطبيق على جهاز/محاكي مستقل عن جهاز الـ Customer
flutter run
```

---

## 📦 3. المكتبات والأدوات الإلزامية (Mandatory Stack Wrappers)

يُمنع استدعاء الحزم مباشرة داخل الـ Views؛ يتم استخدام الـ Helpers والـ Repositories المعرّفة في المشروع فقط:

| الحزمة (Package) | الاستخدام في Vendor App | الـ Wrapper الإلزامي |
| :--- | :--- | :--- |
| **`flutter_bloc` + `equatable`** | إدارة الحالة بنمط Cubit مع حالات غير قابلة للتعديل | `Cubit<State>` في `view_model/` |
| **`cloud_firestore`** | إضافة وحذف التصنيفات، تسجيل الأماكن، جلب الحجوزات والاستماع اللحظي | عبر `Repositories` + `FirebaseService` |
| **`geolocator`** | التقاط إحداثيات GPS تلقائياً للمكان دون إدخال يدوي | `LocationService` في `lib/core/services/` |
| **`image_picker`** | اختيار صورة المكان من الكاميرا أو المعرض | `ImagePickerService` في `lib/core/services/` |
| **`flutter_local_notifications`** | إطلاق إشعار محلي فوري عند حجز أي عميل لغرفة | `NotificationService` في `lib/core/services/` |
| **`shared_preferences`** | حفظ الثيم (`Light/Dark`) واللغة (`AR/EN`) محلياً | `CacheHelper` + `AppLocalKeys` |
| **`shimmer`** | عرض Shimmer أثناء انتظار تحميل الأماكن والتصنيفات والحجوزات | `AppShimmer` في `lib/shared/` |
| **`flutter_screenutil`** | ضبط الأبعاد والمسافات والخطوط بناءً على مقاس فيجما `393×852` | `.w`, `.h`, `.r`, `.sp` |
| **`intl`** | تنسيق تواريخ الحجز وأوقات الإنشاء | `DateExtensions` في `lib/core/utils/` |

---

## 🏗️ 4. بنية المشروع (MVVM Folder Structure)

```text
lib/
├── main.dart                               # تهيئة Firebase, CacheHelper, NotificationService
├── app.dart                                # إعدادات ScreenUtil (393×852), ThemeCubit, LocaleCubit
├── firebase_options.dart                   # خيارات اتصال Firebase بمشروع cospacecustomer
├── l10n/                                   # ملفات الترجمة (app_ar.arb, app_en.arb)
│
├── core/                                   # الملفات الأساسية المشتركة
│   ├── constants/
│   │   ├── app_colors.dart                 # ألوان Light & Dark الموحدة
│   │   ├── app_constants.dart              # maxSeats = 6 والمواعيد الـ 5 الثابتة ومجموعات Firestore
│   │   ├── app_enums.dart                  # Enums (LocationStatus, ImageSourceType)
│   │   ├── app_fonts.dart                  # أوزان وأحجام الخطوط
│   │   ├── app_icons.dart                  # أيقونات التطبيق
│   │   └── app_sizes.dart                  # أبعاد التصميم (393×852)
│   │
│   ├── services/
│   │   ├── firebase_service.dart           # مرجعيات Firestore
│   │   ├── location_service.dart           # التقاط GPS التلقائي والتحقق من الصلاحيات
│   │   ├── notification_service.dart       # تهيئة وعرض الإشعارات المحلية
│   │   └── image_picker_service.dart       # التقاط الصور من الكاميرا أو المعرض
│   │
│   ├── storage/
│   │   ├── cache_helper.dart               # SharedPreferences للإعدادات غير الحساسة
│   │   └── local_keys.dart                 # مفاتيح التخزين
│   │
│   ├── theme/
│   │   ├── app_theme.dart                  # تعريف Light & Dark ThemeData
│   │   └── theme_cubit.dart                # إدارة حالة الثيم
│   │
│   └── utils/
│       ├── extensions/
│       │   ├── context_extensions.dart
│       │   ├── date_extensions.dart
│       │   └── string_extensions.dart
│       └── locale_cubit.dart               # إدارة اللغة (AR/EN)
│
├── features/                               # ميزات تطبيق المالك (Vendor Features)
│   ├── categories/                         # 1. إدارة التصنيفات (إضافة وحذف)
│   │   ├── model/
│   │   │   ├── category_model.dart
│   │   │   └── categories_repository.dart
│   │   ├── view/
│   │   │   ├── categories_screen.dart
│   │   │   └── add_category_dialog.dart
│   │   ├── view_model/
│   │   │   ├── categories_cubit.dart
│   │   │   └── categories_state.dart
│   │   └── widgets/
│   │       └── category_list_tile.dart
│   │
│   ├── venues/                             # 2. إضافة وتسجيل مساحة عمل مع GPS وصورة
│   │   ├── model/
│   │   │   ├── venue_model.dart
│   │   │   └── venues_repository.dart
│   │   ├── view/
│   │   │   ├── venues_list_screen.dart
│   │   │   └── add_venue_screen.dart
│   │   ├── view_model/
│   │   │   ├── venues_cubit.dart
│   │   │   └── venues_state.dart
│   │   └── widgets/
│   │       ├── venue_image_picker_widget.dart
│   │       ├── venue_gps_location_field.dart
│   │       └── venue_summary_card.dart
│   │
│   ├── bookings/                           # 3. استعراض الغرف المحجوزة والمواعيد
│   │   ├── model/
│   │   │   ├── reservation_model.dart
│   │   │   └── bookings_repository.dart
│   │   ├── view/
│   │   │   ├── bookings_dashboard_screen.dart
│   │   │   └── booking_details_sheet.dart
│   │   ├── view_model/
│   │   │   ├── bookings_cubit.dart
│   │   │   └── bookings_state.dart
│   │   └── widgets/
│   │       ├── booking_card_widget.dart
│   │       └── booked_rooms_indicator.dart
│   │
│   └── notifications/                      # 4. الاستماع اللحظي لإشعارات الحجوزات من العميل
│       ├── model/
│       │   ├── vendor_notification_model.dart
│       │   └── notifications_repository.dart
│       ├── view/
│       │   └── notifications_screen.dart
│       ├── view_model/
│       │   ├── notifications_cubit.dart
│       │   └── notifications_state.dart
│       └── widgets/
│           └── notification_card.dart
│
└── shared/                                 # العناصر المشتركة على مستوى التطبيق
    ├── app_shimmer.dart                    # Shimmer Skeletons للقوائم والبطاقات
    ├── custom_button.dart
    ├── custom_text_field.dart
    └── empty_error_states.dart
```

---

## 📖 5. شرح البنية المعمارية ومنطق الإشعارات اللحظية (Real-time MVVM)

### أ. التكامل المشترك مع Customer App في Firestore
يستخدم تطبيق المالك نفس مجموعات البيانات التي يستخدمها تطبيق العميل في مشروع `cospacecustomer`:
* `categories`: تصنيفات مساحات العمل (`id`, `name`).
* `venues`: الأماكن والمساحات (`id`, `name`, `description`, `categoryId`, `imageUrl`, `roomsCount`, `lat`, `lng`).
* `reservations`: الحجوزات الذرية المؤكدة (`uniqueSlotLockId`, `venueId`, `venueName`, `customerId`, `roomNumber`, `seatsCount`, `reservationDate`, `timeSlot`).
* `vendor_notifications`: الإشعارات اللحظية الصادرة من Customer App فور إتمام أي حجز (`venueId`, `venueName`, `customerName`, `roomNumber`, `reservationDate`, `timeSlot`, `createdAt`, `isRead`).

### ب. منطق الاستماع اللحظي وإطلاق الإشعار المحلي (`Realtime Notification Listener`)
1. يشترك `NotificationsCubit` في `Stream` يراقب المستندات الجديدة داخل `vendor_notifications`.
2. عند إضافة مستند جديد، يقوم الـ Cubit باستدعاء `NotificationService.showNotification()` ليظهر للمالك إشعار محلي فوري على شاشته.
3. يتم تحديث واجهة الإشعارات وقائمة الحجوزات في الوقت الفعلي دون الحاجة لإعادة فتح التطبيق أو سحب الشاشة للتحديث.

```dart
// الاستماع اللحظي داخل NotificationsCubit
void listenToRealtimeNotifications() {
  _notificationsSubscription?.cancel();
  _notificationsSubscription = _repository
      .getNotificationsStream()
      .listen((notifications) {
    if (notifications.isNotEmpty && _hasNewUnread(notifications)) {
      final latest = notifications.first;
      NotificationService.instance.showBookingNotification(
        title: 'New Booking at ${latest.venueName}!',
        body: 'Room #${latest.roomNumber} booked by ${latest.customerName} on ${latest.reservationDate} at ${latest.timeSlot}',
      );
    }
    emit(NotificationsLoaded(notifications));
  });
}
```

### ج. نموذج المكان والتقاط الـ GPS تلقائياً
يحتوي `VenueModel` على إحداثيات الـ GPS المسحوبة تلقائياً:
```dart
class VenueModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String imageUrl;
  final int roomsCount;
  final double lat;
  final double lng;

  const VenueModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.imageUrl,
    required this.roomsCount,
    required this.lat,
    required this.lng,
  });
  // ...
}
```

---

## 🧱 6. قواعد الكود النظيف ومبادئ OOP & SOLID (Clean Code Rules)

1. **تسمية تكشف القصد:**
   * استخدام دوال معبرة: `fetchCurrentLocation()`, `pickImageFromCamera()`, `deleteCategory()`, `listenToIncomingBookings()`.
2. **المسؤولية الواحدة (SRP):**
   * عزل خدمة الموقع الجغرافي تماماً في `LocationService` وعدم استدعاء `Geolocator` داخل الـ Widgets أو الـ Views.
   * عزل التقاط الصور في `ImagePickerService`.
   * عزل الإشعارات المحلية في `NotificationService`.
3. **ثوابت الدومين في `AppConstants`:**
   * الحد الأقصى للكراسي (`6`)، الحد الأدنى للغرف (`1`)، والمواعيد الـ 5 الثابتة تُستدعى من `AppConstants` حصراً.
4. **التعامل مع الحالات (`Loading / Empty / Error / Success`):**
   * عرض `AppShimmer` أثناء التحميل.
   * عرض `EmptyStateWidget` واضحة عند عدم وجود تصنيفات أو حجوزات بعد.
   * عرض رسائل خطأ واضحة مع إمكانية إعادة المحاولة عند انقطاع الاتصال أو رفض الصلاحيات.

---

## 🎨 7. نظام الثيمات والألوان والخطوط (Theming System)

يدعم التطبيق كلاً من **Light Mode** و **Dark Mode** بتبديل ديناميكي عبر `ThemeCubit`:
* يتم استهلاك الألوان حصرياً من `context.colorScheme`، ويُمنع استخدام ألوان ثابتة كـ `Colors.blue` أو `Colors.white` مباشرة داخل الـ Views.
* بطاقات الحجوزات وحالات الغرف تلتزم بنفس الهوية البصرية لتطبيق العميل.

---

## 📱 8. التكيف مع الشاشات (Responsive Design - 393×852)

* المقاس القياسي المعتمد هو **`393 × 852`** المعرّف في `ScreenUtilInit`.
* قفل تكبير خط النظام إجباري داخل `MaterialApp.builder` عبر `textScaler: TextScaler.noScaling`.
* استخدام وحدات التجاوب دائماً: `.w` للعرض، `.h` للارتفاع، `.sp` لحجم الخطوط، و `.r` لتدوير الزوايا.

---

## 🌍 9. اللغات ومحاذاة RTL المنطقية (i18n & RTL Alignment)

1. **دعم كامل للغتين (AR/EN):**
   * جميع النصوص (إضافة مكان، الغرف المحجوزة، التقاط الموقع، الإشعارات) تُجلب عبر `context.l10n.*` من ملفات `app_ar.arb` و `app_en.arb`.
2. **محاذاة RTL المنطقية:**
   * استخدام `EdgeInsetsDirectional` بدلاً من `EdgeInsets`.
   * استخدام `CrossAxisAlignment.start` و `TextAlign.start` بدلاً من `left`.

---

## 🔒 10. قواعد الصلاحيات وإدارة الموارد (Permissions & Lifecycle Rules)

1. **صلاحية الموقع الجغرافي (`Location Permission`):**
   * التحقق من تفعيل خدمة الـ GPS بالجهاز (`isLocationServiceEnabled`).
   * طلب الصلاحية المناسبة (`requestPermission`) وإذا رُفضت يتم توجيه المستخدم لفتح الإعدادات بلطف وتوضيح السبب.
2. **صلاحيات الكاميرا والمعرض (`Camera & Photo Library`):**
   * إضافة المفاتيح اللازمة في `AndroidManifest.xml` و `Info.plist`.
3. **صلاحيات الإشعارات المحلية (`Notification Permission`):**
   * طلب صلاحية الإشعارات (`POST_NOTIFICATIONS`) لأجهزة أندرويد 13+ و iOS فور بدء التطبيق.
4. **إدارة الذاكرة والاشتراكات اللحظية:**
   * إغلاق كافة اشتراكات الـ `StreamSubscription` الخاصة بـ `vendor_notifications` و `reservations` داخل دالة `close()` في الـ Cubits المعنية لمنع تسريب الذاكرة (`Memory Leaks`).

---

## 🔀 11. إدارة Git وسيناريو الاختبار النهائي (End-to-End Scenario)

```bash
# إنشاء فرع ميزات الـ Vendor
git checkout -b feature/vendor-mvvm-implementation

# فحص جودة الكود والاختبارات
flutter analyze
flutter test

# حفظ التعديلات
git add .
git commit -m "feat(vendor): implement categories, venue registration with GPS, and realtime booking listener"
```

### قائمة الفحص النهائية وسيناريو التسليم (Vendor Checklist)
- [ ] الدخول إلى التطبيق مباشرة بدون شاشة تسجيل دخول أو مصادقة.
- [ ] إضافة تصنيف مساحة عمل جديد بنجاح، وظهوره الفوري في تطبيق الـ Customer.
- [ ] حذف تصنيف مساحة عمل بنجاح.
- [ ] تسجيل مساحة عمل جديدة:
  - التقاط الموقع الجغرافي عبر الـ GPS تلقائياً بنجاح وتعبئة الإحداثيات دون إمكانية تعديلها يدوياً.
  - اختيار صورة من الكاميرا أو المعرض وعرضها بالمعاينة.
  - إدخال الاسم، الوصف، وعدد الغرف.
- [ ] استعراض قائمة الحجوزات والمواعيد والغرف المحجوزة في الوقت الفعلي.
- [ ] قيام عميل بحجز غرفة من تطبيق Customer App، والتأكد من وصول إشعار محلي فوري (`Local Notification`) لجهاز الـ Vendor وتحديث القائمة لحظياً.
- [ ] التحقق من خلو المشروع تماماً من أي تحذيرات (`flutter analyze`) ونجاح كافة الاختبارات (`flutter test`).
