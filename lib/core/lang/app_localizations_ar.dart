// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get somethingWentWrong => 'حدث خطأ ما';

  @override
  String errorInLoginMethod(Object error) {
    return 'خطأ في تسجيل الدخول: $error';
  }

  @override
  String errorInLoginMethodCatch(Object error) {
    return 'حدث خطأ أثناء تسجيل الدخول: $error';
  }

  @override
  String get done => 'تم';

  @override
  String get selectionCashier => 'اختيار الكاشير';

  @override
  String cashier(Object cashierId) {
    return 'كاشير رقم $cashierId';
  }

  @override
  String get welcomeBack => 'أهلاً بعودتك';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get pleaseFillTheFields => 'من فضلك املأ جميع الحقول';

  @override
  String addAddressFor(Object userName) {
    return 'إضافة عنوان لـ $userName';
  }

  @override
  String userInfo(Object userName) {
    return 'الاسم: $userName';
  }

  @override
  String phoneInfo(Object phoneNumber) {
    return 'الموبايل: $phoneNumber';
  }

  @override
  String get locationInformation => 'بيانات الموقع';

  @override
  String get address => 'العنوان';

  @override
  String get street => 'الشارع';

  @override
  String get buildingNo => 'رقم العقار';

  @override
  String get floorNo => 'رقم الدور';

  @override
  String get apartment => 'رقم الشقة';

  @override
  String get map => 'الخريطة';

  @override
  String get additionalNotes => 'ملاحظات إضافية';

  @override
  String get addressType => 'نوع العنوان';

  @override
  String get cancel => 'إلغاء';

  @override
  String get addAddress => 'إضافة العنوان';

  @override
  String get pleaseFillAllRequiredFields =>
      'من فضلك املأ جميع الحقول المطلوبة (*)';

  @override
  String get city => 'المدينة';

  @override
  String get zone => 'المنطقة';

  @override
  String get home => 'المنزل';

  @override
  String get work => 'العمل';

  @override
  String get other => 'أخرى';

  @override
  String get selectType => 'اختر النوع';

  @override
  String get takeAway => 'استلام من الفرع';

  @override
  String get viewOrders => 'عرض الطلبات';

  @override
  String get clearCart => 'إفراغ السلة';

  @override
  String get confirmClearCart => 'هل تريد حذف جميع المنتجات من السلة؟';

  @override
  String get clearAll => 'حذف الكل';

  @override
  String clearAllItems(Object itemCount) {
    return 'حذف جميع المنتجات ($itemCount)';
  }

  @override
  String get applyOfferUsePoints => 'استخدام عرض أو نقاط';

  @override
  String get offerCodeDescription => 'أدخل كود العرض أو كود الولاء الخاص بك';

  @override
  String get enterOfferCode => 'أدخل كود العرض';

  @override
  String get pleaseEnterOfferCode => 'من فضلك أدخل كود العرض';

  @override
  String get checkCode => 'التحقق من الكود';

  @override
  String get applyOfferPoints => 'تطبيق النقاط ';

  @override
  String get applyDealCode => 'تطبيق كود الخصم';

  @override
  String get dealCodeDescription => 'أدخل كود الطلب الخاص بك للتحقق منه';

  @override
  String get enterDealCode => 'أدخل كود الطلب';

  @override
  String get pleaseEnterDealCode => 'من فضلك أدخل كود الصفقة';

  @override
  String get checkDeal => 'التحقق من الطلب';

  @override
  String get applyDeal => 'اتمام العرض';

  @override
  String get item => 'المنتج';

  @override
  String get price => 'السعر';

  @override
  String get qty => 'الكمية';

  @override
  String get total => 'الإجمالي';

  @override
  String get actions => 'الإجراءات';

  @override
  String get cartIsEmpty => 'السلة فارغة';

  @override
  String get addItemsToGetStarted => 'أضف منتجات للبدء';

  @override
  String get subTotal => 'المجموع الفرعي';

  @override
  String get tax => 'الضريبة';

  @override
  String get discount => 'الخصم';

  @override
  String get amountToPay => 'المبلغ المطلوب';

  @override
  String get checkout => 'إتمام الطلب';

  @override
  String get errorSavingPendingOrder => 'حدث خطأ في حفظ الطلب';

  @override
  String get saveAsPending => 'حفظ كطلب معلق';

  @override
  String get dineIn => 'صالة';

  @override
  String get saveOrder => 'حفظ الطلب';

  @override
  String get makeAvailable => 'تجهيز للاستلام';

  @override
  String get loadingOrders => 'جاري تحميل الطلبات...';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get searchOrderNumber => 'ابحث برقم الطلب';

  @override
  String orders(Object orderType) {
    return 'الطلبات: $orderType';
  }

  @override
  String ordersCount(Object orderCount) {
    return '($orderCount)';
  }

  @override
  String get refresh => 'تحديث';

  @override
  String get noOrdersFound => 'لا توجد طلبات';

  @override
  String get preparing => 'جاري التحضير';

  @override
  String get readyForPickup => 'جاهز للاستلام';

  @override
  String get ready => 'جاهز';

  @override
  String get items => 'المنتجات:';

  @override
  String get noItems => 'لا توجد منتجات';

  @override
  String get selectCategory => 'اختر القسم';

  @override
  String get selectProduct => 'اختر المنتج';

  @override
  String get searchProducts => 'ابحث عن منتج...';

  @override
  String get active => 'نشط';

  @override
  String get inactive => 'غير نشط';

  @override
  String get editProfile => 'تعديل البيانات';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get confirmLogout => 'هل تريد تسجيل الخروج؟';

  @override
  String get logoutFailed => 'فشل تسجيل الخروج. حاول مرة أخرى';

  @override
  String get tapToChangePhoto => 'اضغط لتغيير الصورة';

  @override
  String get leaveEmptyToKeepCurrent =>
      'اتركه فارغاً للإبقاء على البيانات الحالية';

  @override
  String get profileUpdatedSuccessfully => 'تم تحديث البيانات بنجاح';

  @override
  String get failedToUpdateProfile => 'فشل تحديث البيانات';

  @override
  String get save => 'حفظ';

  @override
  String get takeaway => 'تيك اواي';

  @override
  String get delivery => 'توصيل';

  @override
  String get personalInformation => 'البيانات الشخصية';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get phoneNumber => 'رقم الموبايل';

  @override
  String get phone2 => 'موبايل إضافي';

  @override
  String get saveUser => 'حفظ البيانات';

  @override
  String get favorites => 'المفضلة';

  @override
  String get failed => 'فشل';

  @override
  String get searchNameOrPhone => 'ابحث بالاسم أو رقم الموبايل';

  @override
  String get addUser => 'إضافة عميل';

  @override
  String get backToSearch => 'رجوع للبحث';

  @override
  String get youCanSearchNow => 'يمكنك البحث الآن...';

  @override
  String get cash => 'كاش';

  @override
  String get vodafoneCash => 'فودافون كاش';

  @override
  String get bankTransfer => 'تحويل بنكي';

  @override
  String get processPayment => 'إتمام الدفع';

  @override
  String get additionalDiscount => 'خصم إضافي';

  @override
  String get enterDiscountAmount => 'أدخل قيمة الخصم';

  @override
  String get apply => 'تطبيق';

  @override
  String get addAccountSplit => 'تقسيم الفاتورة';

  @override
  String get amountPaidByCustomer => 'المبلغ المدفوع من العميل';

  @override
  String get enterAmountPaid => 'أدخل المبلغ المدفوع';

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get productDiscounts => 'خصومات المنتجات:';

  @override
  String get additionalDiscountColon => 'الخصم الإضافي:';

  @override
  String get totalAmount => 'الإجمالي:';

  @override
  String get splitPayments => 'المبالغ المدفوعة:';

  @override
  String get remaining => 'المتبقي';

  @override
  String get changeDue => 'الباقي';

  @override
  String returnChange(Object change) {
    return 'ارجع $change جنيه للعميل';
  }

  @override
  String get insufficientPayment => 'المبلغ المدفوع غير كافي';

  @override
  String customerOwes(Object amount) {
    return 'باقي على العميل $amount جنيه';
  }

  @override
  String get ok => 'حسناً';

  @override
  String get exactAmountPaid => 'تم دفع المبلغ بالضبط';

  @override
  String get checkDue => 'مراجعة المبلغ';

  @override
  String get pleaseAddPaymentMethod => 'من فضلك اختر طريقة دفع واحدة على الأقل';

  @override
  String failedToCompleteOrder(Object error) {
    return 'فشل إتمام الطلب: $error';
  }

  @override
  String get confirmAndPay => 'تأكيد الدفع';

  @override
  String get noDescriptionAvailable => 'لا يوجد وصف';

  @override
  String get close => 'إغلاق';

  @override
  String get extras => 'إضافات';

  @override
  String get addons => 'الإضافات';

  @override
  String get totalColon => 'الإجمالي:';

  @override
  String get selectVariation => 'اختر نوع المنتج أولاً';

  @override
  String productAddedToCart(Object productName) {
    return 'تم إضافة $productName للسلة';
  }

  @override
  String get addToCart => 'أضف للسلة';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get status => 'الحالة';

  @override
  String get capacity => 'السعة';

  @override
  String get tables => 'الطاولات';

  @override
  String get editUser => 'تعديل بيانات العميل';

  @override
  String get contactInformation => 'بيانات التواصل';

  @override
  String get primaryPhone => 'الموبايل الأساسي';

  @override
  String get secondaryPhone => 'موبايل إضافي';

  @override
  String get totalOrders => 'إجمالي الطلبات';

  @override
  String get building => 'رقم العقار';

  @override
  String get location => 'الموقع';

  @override
  String get notes => 'ملاحظات';

  @override
  String get excludes => 'لا يشمل';

  @override
  String get min => 'الحد الأدنى';

  @override
  String get max => 'الحد الأقصى';

  @override
  String get quantity => 'الكمية';

  @override
  String get noAddressesAvailable => 'لا توجد عناوين مضافة';

  @override
  String get floor => 'الطابق';

  @override
  String get noLocationsAvailable => 'لا توجد مواقع متاحة';

  @override
  String get dineInTables => 'طاولات الصالة';

  @override
  String get mergedTable => 'طاولة مدمجة';

  @override
  String get tableAvailable => 'متاحه';

  @override
  String get tableReserved => 'محجوزة';

  @override
  String get tablePreOrder => 'قيد الطلب';

  @override
  String get tableWithOrder => 'مشغولة';

  @override
  String get tableCheckout => 'تم الحساب';

  @override
  String capacityLabel(Object capacity) {
    return 'السعة: $capacity';
  }

  @override
  String tableStatusChanged(Object status) {
    return 'تم تغيير حالة الطاولة إلى $status';
  }

  @override
  String get failedToChangeTableStatus => 'فشل في تغيير حالة الطاولة';

  @override
  String statusChangeError(Object error) {
    return 'خطأ: $error';
  }

  @override
  String get transferTable => 'نقل الطاولة';

  @override
  String get currentTable => 'الطاولة الحالية';

  @override
  String get selectNewTable => 'اختر الطاولة الجديدة';

  @override
  String get chooseTable => 'اختر طاولة...';

  @override
  String get selectItemsToTransfer => 'اختر المنتجات المراد نقلها';

  @override
  String get noTableSelected => 'لم يتم اختيار طاولة';

  @override
  String get cartIsEmptyCannotTransfer => 'السلة فارغة، لا يمكن نقل الطلب';

  @override
  String get noItemsSelected => 'لم يتم اختيار أي منتجات للنقل';

  @override
  String get ordersTransferredSuccessfully => 'تم نقل الطلبات بنجاح';

  @override
  String get transfer => 'نقل';

  @override
  String get changeTable => 'تغيير الطاولة';

  @override
  String get piece => 'بالقطعه';

  @override
  String get weight => 'بالوزن';

  @override
  String get normal_price => 'الاسعار  العادية';

  @override
  String get invoiceNo => 'رقم الفاتورة';

  @override
  String get date => 'التاريخ';

  @override
  String get time => 'الوقت';

  @override
  String get itemPriceQtyTotalHeader =>
      'الصنف                السعر   الكمية   الإجمالي';

  @override
  String get grandTotal => 'الإجمالي الكلي';

  @override
  String get payment => 'الدفع';

  @override
  String get currency => 'جنيه';

  @override
  String get thankYouMessage => '*** شكرًا لزيارتك ***';

  @override
  String get restaurantName => 'restaurant name';

  @override
  String get noPaymentMethods => 'لا يوجد طرق دفع';

  @override
  String get noActivePaymentMethods => 'لا يوجد طرق دفع فعاله';

  @override
  String cashierActivatedSuccessfully(Object name) {
    return 'تم تفعيل $name بنجاح';
  }

  @override
  String get errorOccurred => 'حدث خطأ';

  @override
  String get noCashiersAvailable => 'لا يوجد كاشير متاح';

  @override
  String get showMore => 'عرض المزيد';

  @override
  String get showLess => 'عرض أقل';

  @override
  String get hiddenCashiers => 'الكاشير المخفي';

  @override
  String get enterModuleOrderNumberOptional => 'أدخل رقم طلب الفئة (اختياري)';

  @override
  String get moduleOrderNumber => 'رقم طلب الفئة';

  @override
  String get pleaseSelectCashier => 'الرجاء اختيار كاشير';

  @override
  String get errorActivatingCashier => 'فشل تفعيل الكاشير';

  @override
  String get errorOpeningShift => 'فشل فتح الوردية';

  @override
  String get selectedCashier => 'الكاشير المختار';

  @override
  String get shiftStatus => 'حالة الوردية';

  @override
  String get youAreCurrentlyOnShift => 'أنت الآن في الوردية عمل';

  @override
  String get backToWork => 'العودة إلى العمل';

  @override
  String get rememberToCloseShiftWhenDone => 'تذكر إغلاق الوردية عند الانتهاء';

  @override
  String get shiftMustBeOpenedFirst => 'يجب فتح الورديه أولاً';

  @override
  String get onlineOrder => 'طلبات أونلاين';

  @override
  String get closeShift => 'إغلاق الوردية';

  @override
  String get areYouSureCloseShift => 'هل أنت متأكد من إغلاق الوردية؟';

  @override
  String get shiftClosedSuccessfully => 'تم إغلاق الوردية بنجاح';

  @override
  String get shiftCloseFailed => 'فشل إغلاق الوردية';

  @override
  String get shift => 'الوردية';

  @override
  String get english => 'EN';

  @override
  String get arabic => 'AR';

  @override
  String get changedToArabic => 'تم التغيير إلى العربية';

  @override
  String get changedToEnglish => 'تم التغيير إلى الإنجليزية';

  @override
  String get egp => 'جنيه';

  @override
  String get kg => 'كجم';

  @override
  String get onlineOrders => 'الطلبات الأونلاين';

  @override
  String get expenses => 'المصروفات';

  @override
  String get noOnlineOrdersYet => 'لا توجد طلبات أونلاين حتى الآن';

  @override
  String get onlineOrdersWillAppearHere =>
      'الطلبات الأونلاين هتظهر هنا لما توصل.';

  @override
  String get noExpensesRecorded => 'لا توجد مصروفات مسجلة حتى الآن';

  @override
  String get expensesWillAppearHere => 'المصروفات المسجلة هتظهر هنا.';

  @override
  String get addExpense => 'إضافة مصروف';

  @override
  String get moduleOrderNumberRequired =>
      'رقم الطلب في الموديول مطلوب عند استخدام اسعار مختلفه';

  @override
  String get enterModuleOrderNumber => 'أدخل رقم طلب الفئة';

  @override
  String get selectDiscount => 'اختر الخصم';

  @override
  String get noDiscount => 'بدون خصم';

  @override
  String get enterDiscountAmountOrLeaveEmpty => 'أدخل المبلغ يدويًا (اختياري)';

  @override
  String get appliedDiscount => 'الخصم المطبق';

  @override
  String get orSelectFromList => 'أو اختر من القائمة';

  @override
  String get selectDiscountFromList => 'اختر خصم من القائمة';

  @override
  String get enterDiscountAmountOrCode => 'أدخل قيمة الخصم أو الكود';

  @override
  String get dealAppliedSuccessfully => 'تم تطبيق العرض بنجاح!';

  @override
  String get codeExpired => 'الكود منتهي الصلاحية';

  @override
  String get invalidCode => 'كود العرض غير صالح';

  @override
  String get networkError => 'خطأ في الشبكة، حاول مرة أخرى';

  @override
  String get invalidCodeFormat => 'الكود يجب أن يحتوي على أرقام فقط';

  @override
  String get required => 'مطلوب';

  @override
  String get minimumSelection => 'الحد الأدنى للاختيار';

  @override
  String get maximumSelection => 'الحد الأقصى للاختيار';

  @override
  String get pleaseSelect => 'الرجاء اختيار';

  @override
  String get confirmRewardPurchase => 'هل أنت متأكدة من شراء العرض؟';

  @override
  String confirmAddingItem(Object points, Object productName) {
    return 'هل أنتِ متأكدة من إضافة $productName مقابل $points نقطة؟';
  }

  @override
  String get confirmOffer => 'هل أنت متأكدة من تأكيد العرض؟';

  @override
  String get free => 'مجاني';

  @override
  String get pendingOrders => 'الطلبات قيد الانتظار';

  @override
  String get confirm => 'تأكيد';

  @override
  String get table => 'طاولة';

  @override
  String get enterPreparationNumber => 'يرجى إدخال رقم التحضير';

  @override
  String get preparationNumber => 'رقم التحضير';

  @override
  String get preparationNumberHint => 'أدخل رقم التحضير هنا';

  @override
  String get products => 'منتجات';

  @override
  String get customerInformation => 'معلومات العميل';

  @override
  String get changeRestaurant => 'تغيير المطعم / الفرع';

  @override
  String get restaurantLogin => 'تسجيل دخول المطعم';

  @override
  String get welcomeMessage =>
      'مرحبًا بك في نظام Food2Go POS\nأدخل كود المطعم للمتابعة';

  @override
  String get enterRestaurantCode => 'كود المطعم';

  @override
  String get restaurantCode => 'كود المطعم';

  @override
  String get continueText => 'متابعة';

  @override
  String get pleaseEnterRestaurantCode => 'برجاء إدخال كود المطعم';

  @override
  String get invalidRestaurantCode => 'كود المطعم غير صحيح';

  @override
  String get connectionFailed => 'فشل الاتصال بالسيرفر';

  @override
  String get welcomeToPos =>
      'مرحبًا بك في نظام Food2Go POS\nأدخل كود المطعم الخاص بك للمتابعة';

  @override
  String get areYouSureLogout => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get welcomeBackToShift => 'مرحباً بعودتك للشيفت';

  @override
  String get readyToStartShift => 'جاهز لبدء الشيفت؟';

  @override
  String get yourShiftIsStillActive => 'شيفتك لا يزال نشطاً';

  @override
  String get clickToOpenShift => 'اضغط لفتح شيفت جديد';

  @override
  String get openShift => 'فتح الشيفت';

  @override
  String get shiftOpenedSuccessfully => 'تم فتح الشيفت بنجاح';

  @override
  String get failedToOpenShift => 'فشل فتح الشيفت';

  @override
  String get pleaseOpenShiftFirst => 'يرجى فتح الشيفت أولاً';

  @override
  String get noCashierSelected => 'لم يتم اختيار كاشير';

  @override
  String get warning => 'تحذير';

  @override
  String get shiftStillOpenWarning =>
      'الشيفت لا يزال مفتوحاً. هل تريد تسجيل الخروج بدون إغلاق الشيفت؟';

  @override
  String get continueLogout => 'متابعة الخروج';

  @override
  String get currentHall => 'الصالة الحالية';

  @override
  String get freeDiscount => 'خصم مجاني (للمسؤول فقط)';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة';

  @override
  String get serviceFees => 'رسوم الخدمة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get printer => 'طابعة';

  @override
  String get language => 'لغة';

  @override
  String get dueUsers => 'عملاء بمبالغ متأخرة';

  @override
  String get all => 'الكل';

  @override
  String get subtotalBeforeDiscount => 'المجموع قبل الخصم';

  @override
  String get subtotalAfterProductDiscount => 'المجموع الصافي بعد خصم المنتجات';

  @override
  String get deliveryFees => 'رسوم التوصيل';

  @override
  String get collectPayment => 'تحصيل الدفعة';

  @override
  String get financialAccount => 'الحساب المالي';

  @override
  String get selectAccount => 'اختر الحساب';

  @override
  String get descriptionRequired => 'الوصف (مطلوب)';

  @override
  String get descriptionHint => 'اكتب وصف الدفعة هنا';

  @override
  String get transitionIdOptional => 'رقم المعاملة (اختياري)';

  @override
  String get transitionIdHint => 'مثال: TXN-123456';

  @override
  String get selectedOrders => 'الطلبات المختارة';

  @override
  String get confirmCollection => 'تأكيد التحصيل';

  @override
  String get paymentSuccess => 'تم تحصيل الدفعة بنجاح';

  @override
  String get paymentFailed => 'فشل في تحصيل الدفعة';

  @override
  String get noFinancialAccounts => 'لا توجد حسابات مالية متاحة';

  @override
  String get deliveryManagement => 'إدارة التوصيل';

  @override
  String get allOrders => 'كل الطلبات';

  @override
  String get current => 'الحالية';

  @override
  String get history => 'التاريخ';

  @override
  String get noHistoryFound => 'لا يوجد سجل';

  @override
  String get id => 'معرف';

  @override
  String get orderNumber => 'رقم الطلب';

  @override
  String get customer => 'العميل';

  @override
  String get phone => 'الهاتف';

  @override
  String get amount => 'المبلغ';

  @override
  String get na => 'غير متوفر';

  @override
  String get onTheWay => 'في الطريق';

  @override
  String get cashOnHand => 'النقدي بحوزته';

  @override
  String get chooseDeliveryMan => 'اختر مندوب التوصيل';

  @override
  String get noDeliveryMenAvailable => 'لا يوجد مندوبين توصيل';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get selectAll => 'تحديد الكل';

  @override
  String get clear => 'مسح';

  @override
  String get assign => 'تعيين';

  @override
  String get ordersAssignedSuccessfully => 'تم تعيين الطلبات بنجاح';

  @override
  String get selected => 'selected';

  @override
  String get branch => 'فرع';

  @override
  String get clearFilter => 'الغاء الفلتر';

  @override
  String get confirmSelectedAsReturned => 'تأكيد كمرتج';

  @override
  String get enterPasswordToConfirm => 'أدخل كلمة المرور لتأكيد إغلاق الشيفت';

  @override
  String get currentCashInDrawer => 'كم المبلغ الموجود فعليًا في العلبة الآن؟';

  @override
  String get pleaseEnterPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get pleaseEnterValidAmount => 'يرجى إدخال مبلغ صحيح';

  @override
  String get invalidPasswordOrError => 'كلمة المرور غير صحيحة أو حدث خطأ';

  @override
  String get confirmAndSend => 'تأكيد وإرسال';

  @override
  String get included => 'متضمنة';

  @override
  String get withVariations => 'السعر بالاضافات';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get notificationsWillAppearHere => 'الإشعارات الجديدة ستظهر هنا';

  @override
  String get markAllAsRead => 'تحديد الكل كمقروء';

  @override
  String get clearAllNotifications => 'مسح جميع الإشعارات';

  @override
  String get clearAllNotificationsConfirm =>
      'هل أنت متأكد من مسح جميع الإشعارات؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get noteWillBeSavedWithOrder => 'سيتم حفظ الملاحظة مع الطلب المعلق';

  @override
  String get enterOrderNote => 'اكتب أي ملاحظات خاصة بالطلب (اختياري)';

  @override
  String get printUserReceipt => 'طباعة ايصال العميل ';

  @override
  String get printNumberOrderTakeAway => 'طباعة رقم الطلب للتيك أواي ';

  @override
  String get printingUserTokenEnabled => 'سيتم طباعة ايصال المستخدم ';

  @override
  String get printingUserTokenDisabled => 'لن يتم طباعة توكن المستخدم';

  @override
  String get void_ => 'مسح ';

  @override
  String get addToOrder => 'أضف إلى الطلب ';

  @override
  String get specialInstructions => 'ملاحظات خاصة...';

  @override
  String get lastOrders => 'آخر الطلبات';

  @override
  String get settingsSavedSuccessfully => '✅ تم حفظ الإعدادات بنجاح!';

  @override
  String get printerSetup => '🖨️ إعداد الطابعة';

  @override
  String get saveConfiguration => 'حفظ الإعدادات';

  @override
  String get note => 'ملاحظة';

  @override
  String get connectionSuccessful => '✅ تم الاتصال بنجاح!';

  @override
  String get cannotConnect => '❌ لا يمكن الاتصال';

  @override
  String get printerNotResponding => '⚠️ الطابعة لا تستجيب';

  @override
  String get printerTakingTooLong => 'الطابعة تستغرق وقتاً طويلاً للاستجابة.';

  @override
  String get printerUpdatedSuccessfully => '✅ تم تحديث الطابعة بنجاح!';

  @override
  String get update => 'تحديث';

  @override
  String get bluetoothNotEnabled => '⚠️ يرجى تفعيل البلوتوث من إعدادات الهاتف';

  @override
  String get noPairedDevices =>
      'لم يتم العثور على أجهزة مقترنة. تأكد من اقتران الطابعة من إعدادات الهاتف أولاً.';

  @override
  String connectedSuccessfully(Object device) {
    return '✅ تم الاتصال بـ $device بنجاح';
  }

  @override
  String get failedToConnect =>
      '❌ تعذر الاتصال بالطابعة (تأكد أنها قيد التشغيل وغير متصلة بجهاز آخر)';

  @override
  String get bluetoothPermissionRequired => 'إذن البلوتوث مطلوب';

  @override
  String get bluetoothPermissionDescription =>
      'التطبيق يحتاج إذن \"الأجهزة القريبة\" للبحث عن الطابعة. يرجى تفعيله من الإعدادات.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get bluetoothPrinterSetup => 'إعداد طابعة البلوتوث';

  @override
  String get discountOptions => 'خيارات الخصم';

  @override
  String get byCompany => 'بالشركة';

  @override
  String get enterFreeDiscount => 'أدخل الخصم المجاني';

  @override
  String get send => 'إرسال';

  @override
  String get passwordRequiredAtCheckout => 'كلمة المرور مطلوبة عند الدفع';

  @override
  String get enterDiscountCode => 'أدخل كود الخصم';

  @override
  String get markAsDueOrder => 'تسجيل كطلب آجل';

  @override
  String dueTo(Object name) {
    return 'آجل على: $name';
  }

  @override
  String get noDueUsersFound => 'لا يوجد عملاء بمبالغ متأخرة';

  @override
  String get printBill => 'طباعة الفاتورة';

  @override
  String get reports => 'التقارير';

  @override
  String get deliveryReport => 'تقرير الدليفري';

  @override
  String get deliveryOrdersSummary => 'ملخص طلبات الدليفري';

  @override
  String get dineInReport => 'تقرير الصالة';

  @override
  String get hallCaptainOrders => 'طلبات كابتن الصالة';

  @override
  String get switchTabTitle => 'الكارت فيه منتجات';

  @override
  String switchTabContent(int count) {
    return 'يوجد $count منتج في الكارت. ماذا تريد أن تفعل؟';
  }

  @override
  String get switchTabKeep => 'احتفظ للرجوع';

  @override
  String get switchTabClear => 'امسح وانتقل';

  @override
  String get switchTabCancel => 'إلغاء';

  @override
  String get switchTabRestored => 'تم استعادة الكارت!';

  @override
  String get transferToDineIn => 'نقل إلى\nالصالة';

  @override
  String get viewProducts => 'عرض المنتجات';

  @override
  String get priceChangeWarningTitle => 'تحذير تغيير الأسعار';

  @override
  String get priceChangeWarningMessage => 'لديك منتجات في السلة بأسعار مختلفة.';

  @override
  String get priceChangeWarningInfo =>
      'سيتم مسح جميع المنتجات من السلة عند تغيير الأسعار.';

  @override
  String get priceChangeWarningQuestion => 'هل تريد المتابعة؟';

  @override
  String get yesClearCart => 'نعم، امسح السلة';
}
