// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `الرئيسية`
  String get home {
    return Intl.message('الرئيسية', name: 'home', desc: '', args: []);
  }

  /// `السجل`
  String get history {
    return Intl.message('السجل', name: 'history', desc: '', args: []);
  }

  /// `السوق`
  String get market {
    return Intl.message('السوق', name: 'market', desc: '', args: []);
  }

  /// `المزارع`
  String get farms {
    return Intl.message('المزارع', name: 'farms', desc: '', args: []);
  }

  /// `سجل الطلبات`
  String get orderHistory {
    return Intl.message(
      'سجل الطلبات',
      name: 'orderHistory',
      desc: '',
      args: [],
    );
  }

  /// `قائمة المزارع`
  String get farmsList {
    return Intl.message('قائمة المزارع', name: 'farmsList', desc: '', args: []);
  }

  /// `ابحث بالمدينة...`
  String get searchByCity {
    return Intl.message(
      'ابحث بالمدينة...',
      name: 'searchByCity',
      desc: '',
      args: [],
    );
  }

  /// `جاري تحميل المقالات...`
  String get loadingArticles {
    return Intl.message(
      'جاري تحميل المقالات...',
      name: 'loadingArticles',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على مقالات`
  String get noArticlesFound {
    return Intl.message(
      'لم يتم العثور على مقالات',
      name: 'noArticlesFound',
      desc: '',
      args: [],
    );
  }

  /// `جرب تعديل معايير البحث`
  String get tryModifyingSearch {
    return Intl.message(
      'جرب تعديل معايير البحث',
      name: 'tryModifyingSearch',
      desc: '',
      args: [],
    );
  }

  /// `اسم المزارع`
  String get farmerName {
    return Intl.message('اسم المزارع', name: 'farmerName', desc: '', args: []);
  }

  /// `هذه الصفحة مخصصة للفلاحين فقط.`
  String get farmersOnlyPage {
    return Intl.message(
      'هذه الصفحة مخصصة للفلاحين فقط.',
      name: 'farmersOnlyPage',
      desc: '',
      args: [],
    );
  }

  /// `بحث بالاسم أو رقم الهاتف أو التاريخ...`
  String get searchNamePhoneDate {
    return Intl.message(
      'بحث بالاسم أو رقم الهاتف أو التاريخ...',
      name: 'searchNamePhoneDate',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في جلب الطلبات: {error}`
  String errorFetchingOrders(String error) {
    return Intl.message(
      'خطأ في جلب الطلبات: $error',
      name: 'errorFetchingOrders',
      desc: '',
      args: [error],
    );
  }

  /// `لا توجد طلبات حالياً.`
  String get noOrdersCurrently {
    return Intl.message(
      'لا توجد طلبات حالياً.',
      name: 'noOrdersCurrently',
      desc: '',
      args: [],
    );
  }

  /// `تاريخ الطلب: {date}`
  String orderDate(String date) {
    return Intl.message(
      'تاريخ الطلب: $date',
      name: 'orderDate',
      desc: '',
      args: [date],
    );
  }

  /// `🚫 تم حذف المنتج`
  String get productDeleted {
    return Intl.message(
      '🚫 تم حذف المنتج',
      name: 'productDeleted',
      desc: '',
      args: [],
    );
  }

  /// `قبول`
  String get accept {
    return Intl.message('قبول', name: 'accept', desc: '', args: []);
  }

  /// `رفض`
  String get refuse {
    return Intl.message('رفض', name: 'refuse', desc: '', args: []);
  }

  /// `✅ تم قبول الطلب`
  String get orderAccepted {
    return Intl.message(
      '✅ تم قبول الطلب',
      name: 'orderAccepted',
      desc: '',
      args: [],
    );
  }

  /// `❌ تم رفض الطلب`
  String get orderRefused {
    return Intl.message(
      '❌ تم رفض الطلب',
      name: 'orderRefused',
      desc: '',
      args: [],
    );
  }

  /// `قيد الانتظار`
  String get pending {
    return Intl.message('قيد الانتظار', name: 'pending', desc: '', args: []);
  }

  /// `مقبول`
  String get accepted {
    return Intl.message('مقبول', name: 'accepted', desc: '', args: []);
  }

  /// `مرفوض`
  String get refused {
    return Intl.message('مرفوض', name: 'refused', desc: '', args: []);
  }

  /// `مكتمل`
  String get completed {
    return Intl.message('مكتمل', name: 'completed', desc: '', args: []);
  }

  /// `لا يمكن فتح تطبيق الاتصال`
  String get cannotOpenDialer {
    return Intl.message(
      'لا يمكن فتح تطبيق الاتصال',
      name: 'cannotOpenDialer',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في محاولة الاتصال`
  String get errorMakingCall {
    return Intl.message(
      'خطأ في محاولة الاتصال',
      name: 'errorMakingCall',
      desc: '',
      args: [],
    );
  }

  /// `حدث خطأ أثناء تحديث الطلب`
  String get errorUpdatingOrder {
    return Intl.message(
      'حدث خطأ أثناء تحديث الطلب',
      name: 'errorUpdatingOrder',
      desc: '',
      args: [],
    );
  }

  /// `سجل الطلبات`
  String get orders_history {
    return Intl.message(
      'سجل الطلبات',
      name: 'orders_history',
      desc: '',
      args: [],
    );
  }

  /// `قائمة المزارع`
  String get farms_list {
    return Intl.message(
      'قائمة المزارع',
      name: 'farms_list',
      desc: '',
      args: [],
    );
  }

  /// `ابحث بالمدينة...`
  String get search_by_city {
    return Intl.message(
      'ابحث بالمدينة...',
      name: 'search_by_city',
      desc: '',
      args: [],
    );
  }

  /// `تحميل المقالات...`
  String get loading_articles {
    return Intl.message(
      'تحميل المقالات...',
      name: 'loading_articles',
      desc: '',
      args: [],
    );
  }

  /// `لم يتم العثور على مقالات`
  String get no_articles_found {
    return Intl.message(
      'لم يتم العثور على مقالات',
      name: 'no_articles_found',
      desc: '',
      args: [],
    );
  }

  /// `جرب تعديل معايير البحث`
  String get modify_search_criteria {
    return Intl.message(
      'جرب تعديل معايير البحث',
      name: 'modify_search_criteria',
      desc: '',
      args: [],
    );
  }

  /// `اسم المزارع`
  String get farmer_name {
    return Intl.message('اسم المزارع', name: 'farmer_name', desc: '', args: []);
  }

  /// `اتصال`
  String get call {
    return Intl.message('اتصال', name: 'call', desc: '', args: []);
  }

  /// `التنقل`
  String get navigate {
    return Intl.message('التنقل', name: 'navigate', desc: '', args: []);
  }

  /// `الإحداثيات غير متوفرة`
  String get coordinates_unavailable {
    return Intl.message(
      'الإحداثيات غير متوفرة',
      name: 'coordinates_unavailable',
      desc: '',
      args: [],
    );
  }

  /// `إضافة عنصر`
  String get add_item {
    return Intl.message('إضافة عنصر', name: 'add_item', desc: '', args: []);
  }

  /// `الملف الشخصي`
  String get profile {
    return Intl.message('الملف الشخصي', name: 'profile', desc: '', args: []);
  }

  /// `البحث عن المستخدمين`
  String get search_users {
    return Intl.message(
      'البحث عن المستخدمين',
      name: 'search_users',
      desc: '',
      args: [],
    );
  }

  /// `كم`
  String get km {
    return Intl.message('كم', name: 'km', desc: '', args: []);
  }

  /// `المخزون`
  String get stock {
    return Intl.message('المخزون', name: 'stock', desc: '', args: []);
  }

  /// `المسافة`
  String get distance {
    return Intl.message('المسافة', name: 'distance', desc: '', args: []);
  }

  /// `الهاتف`
  String get phone {
    return Intl.message('الهاتف', name: 'phone', desc: '', args: []);
  }

  /// `الموقع`
  String get location {
    return Intl.message('الموقع', name: 'location', desc: '', args: []);
  }

  /// `لوحة تحكم المزارع`
  String get dashboard_title {
    return Intl.message(
      'لوحة تحكم المزارع',
      name: 'dashboard_title',
      desc: '',
      args: [],
    );
  }

  /// `إحصائيات شاملة`
  String get global_stats {
    return Intl.message(
      'إحصائيات شاملة',
      name: 'global_stats',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد مزارع حالياً`
  String get no_farms {
    return Intl.message(
      'لا توجد مزارع حالياً',
      name: 'no_farms',
      desc: '',
      args: [],
    );
  }

  /// `العلف`
  String get feed {
    return Intl.message('العلف', name: 'feed', desc: '', args: []);
  }

  /// `الدجاج الحي`
  String get live_chickens {
    return Intl.message(
      'الدجاج الحي',
      name: 'live_chickens',
      desc: '',
      args: [],
    );
  }

  /// `الدجاج الميت`
  String get dead_chickens {
    return Intl.message(
      'الدجاج الميت',
      name: 'dead_chickens',
      desc: '',
      args: [],
    );
  }

  /// `إجمالي الدجاج`
  String get total_chickens {
    return Intl.message(
      'إجمالي الدجاج',
      name: 'total_chickens',
      desc: '',
      args: [],
    );
  }

  /// `دجاجة`
  String get chicken_unit {
    return Intl.message('دجاجة', name: 'chicken_unit', desc: '', args: []);
  }

  /// `كغ`
  String get kg_unit {
    return Intl.message('كغ', name: 'kg_unit', desc: '', args: []);
  }

  /// `تم الإنشاء`
  String get created_at {
    return Intl.message('تم الإنشاء', name: 'created_at', desc: '', args: []);
  }

  /// `غير معروف`
  String get unknown_supervisor {
    return Intl.message(
      'غير معروف',
      name: 'unknown_supervisor',
      desc: '',
      args: [],
    );
  }

  /// `تعديل`
  String get edit {
    return Intl.message('تعديل', name: 'edit', desc: '', args: []);
  }

  /// `حذف`
  String get delete {
    return Intl.message('حذف', name: 'delete', desc: '', args: []);
  }

  /// `تأكيد الحذف`
  String get delete_confirm {
    return Intl.message(
      'تأكيد الحذف',
      name: 'delete_confirm',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف المزرعة`
  String get delete_message {
    return Intl.message(
      'هل أنت متأكد من حذف المزرعة',
      name: 'delete_message',
      desc: '',
      args: [],
    );
  }

  /// `إلغاء`
  String get cancel {
    return Intl.message('إلغاء', name: 'cancel', desc: '', args: []);
  }

  /// `تم حذف المزرعة بنجاح`
  String get delete_success {
    return Intl.message(
      'تم حذف المزرعة بنجاح',
      name: 'delete_success',
      desc: '',
      args: [],
    );
  }

  /// `فشل حذف المزرعة`
  String get delete_failed {
    return Intl.message(
      'فشل حذف المزرعة',
      name: 'delete_failed',
      desc: '',
      args: [],
    );
  }

  /// `فشل تحميل البيانات`
  String get load_failed {
    return Intl.message(
      'فشل تحميل البيانات',
      name: 'load_failed',
      desc: '',
      args: [],
    );
  }

  /// `نشط`
  String get active {
    return Intl.message('نشط', name: 'active', desc: '', args: []);
  }

  /// `غير نشط`
  String get inactive {
    return Intl.message('غير نشط', name: 'inactive', desc: '', args: []);
  }

  /// `مغلق`
  String get closed {
    return Intl.message('مغلق', name: 'closed', desc: '', args: []);
  }

  /// `غير معروف`
  String get unknown {
    return Intl.message('غير معروف', name: 'unknown', desc: '', args: []);
  }

  /// `دجاج`
  String get app_name {
    return Intl.message('دجاج', name: 'app_name', desc: '', args: []);
  }

  /// `مرحباً بك في تطبيق دجاج`
  String get welcome_message {
    return Intl.message(
      'مرحباً بك في تطبيق دجاج',
      name: 'welcome_message',
      desc: '',
      args: [],
    );
  }

  /// `تسجيل الدخول`
  String get login {
    return Intl.message('تسجيل الدخول', name: 'login', desc: '', args: []);
  }

  /// `اللغة`
  String get language {
    return Intl.message('اللغة', name: 'language', desc: '', args: []);
  }

  /// `الإشعارات`
  String get notifications {
    return Intl.message('الإشعارات', name: 'notifications', desc: '', args: []);
  }

  /// `حول`
  String get about {
    return Intl.message('حول', name: 'about', desc: '', args: []);
  }

  /// `تعديل الملف الشخصي`
  String get editProfile {
    return Intl.message(
      'تعديل الملف الشخصي',
      name: 'editProfile',
      desc: '',
      args: [],
    );
  }

  /// `الإعدادات والخصوصية`
  String get settings {
    return Intl.message(
      'الإعدادات والخصوصية',
      name: 'settings',
      desc: '',
      args: [],
    );
  }

  /// `المساعدة والدعم`
  String get help {
    return Intl.message('المساعدة والدعم', name: 'help', desc: '', args: []);
  }

  /// `تسجيل الخروج`
  String get logout {
    return Intl.message('تسجيل الخروج', name: 'logout', desc: '', args: []);
  }

  /// `هل تريد حقًا تسجيل الخروج؟`
  String get logoutConfirm {
    return Intl.message(
      'هل تريد حقًا تسجيل الخروج؟',
      name: 'logoutConfirm',
      desc: '',
      args: [],
    );
  }

  /// `مربي`
  String get farmer {
    return Intl.message('مربي', name: 'farmer', desc: '', args: []);
  }

  /// `موزع`
  String get distributor {
    return Intl.message('موزع', name: 'distributor', desc: '', args: []);
  }

  /// `المستخدم`
  String get user {
    return Intl.message('المستخدم', name: 'user', desc: '', args: []);
  }

  /// `البحث حسب التاريخ`
  String get searchByDate {
    return Intl.message(
      'البحث حسب التاريخ',
      name: 'searchByDate',
      desc: '',
      args: [],
    );
  }

  /// `مسح البحث`
  String get clearSearch {
    return Intl.message('مسح البحث', name: 'clearSearch', desc: '', args: []);
  }

  /// `التاريخ المختار: {date}`
  String selectedDate(Object date) {
    return Intl.message(
      'التاريخ المختار: $date',
      name: 'selectedDate',
      desc: '',
      args: [date],
    );
  }

  /// `لا توجد رسائل`
  String get noMessages {
    return Intl.message(
      'لا توجد رسائل',
      name: 'noMessages',
      desc: '',
      args: [],
    );
  }

  /// `لا توجد رسائل في هذا التاريخ`
  String get noMessagesForDate {
    return Intl.message(
      'لا توجد رسائل في هذا التاريخ',
      name: 'noMessagesForDate',
      desc: '',
      args: [],
    );
  }

  /// `حاول البحث حسب التاريخ`
  String get trySearchByDate {
    return Intl.message(
      'حاول البحث حسب التاريخ',
      name: 'trySearchByDate',
      desc: '',
      args: [],
    );
  }

  /// `تم العثور على {count} رسالة`
  String messagesFound(Object count) {
    return Intl.message(
      'تم العثور على $count رسالة',
      name: 'messagesFound',
      desc: '',
      args: [count],
    );
  }

  /// `رسالة`
  String get message {
    return Intl.message('رسالة', name: 'message', desc: '', args: []);
  }

  /// `ابحث عن تاريخ ...`
  String get searchHint {
    return Intl.message(
      'ابحث عن تاريخ ...',
      name: 'searchHint',
      desc: '',
      args: [],
    );
  }

  /// `مرحبا بك`
  String get welcome {
    return Intl.message('مرحبا بك', name: 'welcome', desc: '', args: []);
  }

  /// `الخروج من التطبيق؟`
  String get quitAppTitle {
    return Intl.message(
      'الخروج من التطبيق؟',
      name: 'quitAppTitle',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد أنك تريد الخروج من التطبيق؟`
  String get quitAppContent {
    return Intl.message(
      'هل أنت متأكد أنك تريد الخروج من التطبيق؟',
      name: 'quitAppContent',
      desc: '',
      args: [],
    );
  }

  /// `لا`
  String get no {
    return Intl.message('لا', name: 'no', desc: '', args: []);
  }

  /// `نعم`
  String get yes {
    return Intl.message('نعم', name: 'yes', desc: '', args: []);
  }

  /// `أدخل رقم هاتفك`
  String get enterPhone {
    return Intl.message(
      'أدخل رقم هاتفك',
      name: 'enterPhone',
      desc: '',
      args: [],
    );
  }

  /// `(SMS) سيتم إرسال رمز تحقق عبر رسالة قصيرة`
  String get smsInfo {
    return Intl.message(
      '(SMS) سيتم إرسال رمز تحقق عبر رسالة قصيرة',
      name: 'smsInfo',
      desc: '',
      args: [],
    );
  }

  /// `متابعة`
  String get continueText {
    return Intl.message('متابعة', name: 'continueText', desc: '', args: []);
  }

  /// `شروط الاستخدام`
  String get terms {
    return Intl.message('شروط الاستخدام', name: 'terms', desc: '', args: []);
  }

  /// `سياسة الخصوصية`
  String get privacy {
    return Intl.message('سياسة الخصوصية', name: 'privacy', desc: '', args: []);
  }

  /// ` انضم إلينا الآن ... ⭐`
  String get joinNow {
    return Intl.message(
      ' انضم إلينا الآن ... ⭐',
      name: 'joinNow',
      desc: '',
      args: [],
    );
  }

  /// `تفاصيل المزرعة`
  String get farmDetails {
    return Intl.message(
      'تفاصيل المزرعة',
      name: 'farmDetails',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في تحميل البيانات`
  String get loadingDataError {
    return Intl.message(
      'خطأ في تحميل البيانات',
      name: 'loadingDataError',
      desc: '',
      args: [],
    );
  }

  /// `إجمالي الدجاج`
  String get totalChickens {
    return Intl.message(
      'إجمالي الدجاج',
      name: 'totalChickens',
      desc: '',
      args: [],
    );
  }

  /// `الدجاج الحي`
  String get liveChickens {
    return Intl.message(
      'الدجاج الحي',
      name: 'liveChickens',
      desc: '',
      args: [],
    );
  }

  /// `الموت`
  String get mortality {
    return Intl.message('الموت', name: 'mortality', desc: '', args: []);
  }

  /// `كج`
  String get kg {
    return Intl.message('كج', name: 'kg', desc: '', args: []);
  }

  /// `لا توجد سجلات لهذا الشهر.`
  String get noRecordsThisMonth {
    return Intl.message(
      'لا توجد سجلات لهذا الشهر.',
      name: 'noRecordsThisMonth',
      desc: '',
      args: [],
    );
  }

  /// `إضافة سجل جديد`
  String get addNewRecord {
    return Intl.message(
      'إضافة سجل جديد',
      name: 'addNewRecord',
      desc: '',
      args: [],
    );
  }

  /// `التاريخ`
  String get date {
    return Intl.message('التاريخ', name: 'date', desc: '', args: []);
  }

  /// `العمر`
  String get age {
    return Intl.message('العمر', name: 'age', desc: '', args: []);
  }

  /// `العلف (كج)`
  String get feedKg {
    return Intl.message('العلف (كج)', name: 'feedKg', desc: '', args: []);
  }

  /// `الموت`
  String get mortalityCount {
    return Intl.message('الموت', name: 'mortalityCount', desc: '', args: []);
  }

  /// `الدواء`
  String get medicine {
    return Intl.message('الدواء', name: 'medicine', desc: '', args: []);
  }

  /// `ملاحظات`
  String get notes {
    return Intl.message('ملاحظات', name: 'notes', desc: '', args: []);
  }

  /// `الإجراءات`
  String get actions {
    return Intl.message('الإجراءات', name: 'actions', desc: '', args: []);
  }

  /// `تأكيد الحذف`
  String get confirmDelete {
    return Intl.message(
      'تأكيد الحذف',
      name: 'confirmDelete',
      desc: '',
      args: [],
    );
  }

  /// `هل أنت متأكد من حذف هذا السجل؟`
  String get confirmDeleteMessage {
    return Intl.message(
      'هل أنت متأكد من حذف هذا السجل؟',
      name: 'confirmDeleteMessage',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في حذف السجل`
  String get deleteRecordError {
    return Intl.message(
      'خطأ في حذف السجل',
      name: 'deleteRecordError',
      desc: '',
      args: [],
    );
  }

  /// `تعديل السجل`
  String get editRecord {
    return Intl.message('تعديل السجل', name: 'editRecord', desc: '', args: []);
  }

  /// `العمر (أيام)`
  String get ageDays {
    return Intl.message('العمر (أيام)', name: 'ageDays', desc: '', args: []);
  }

  /// `كمية العلف (كج)`
  String get feedAmount {
    return Intl.message(
      'كمية العلف (كج)',
      name: 'feedAmount',
      desc: '',
      args: [],
    );
  }

  /// `عدد الموتى`
  String get deadCount {
    return Intl.message('عدد الموتى', name: 'deadCount', desc: '', args: []);
  }

  /// `ملاحظات`
  String get remarks {
    return Intl.message('ملاحظات', name: 'remarks', desc: '', args: []);
  }

  /// `حفظ`
  String get save {
    return Intl.message('حفظ', name: 'save', desc: '', args: []);
  }

  /// `يرجى إدخال العمر`
  String get pleaseEnterAge {
    return Intl.message(
      'يرجى إدخال العمر',
      name: 'pleaseEnterAge',
      desc: '',
      args: [],
    );
  }

  /// `يرجى إدخال رقم صالح`
  String get pleaseEnterValidNumber {
    return Intl.message(
      'يرجى إدخال رقم صالح',
      name: 'pleaseEnterValidNumber',
      desc: '',
      args: [],
    );
  }

  /// `يرجى إدخال كمية العلف`
  String get pleaseEnterFeedAmount {
    return Intl.message(
      'يرجى إدخال كمية العلف',
      name: 'pleaseEnterFeedAmount',
      desc: '',
      args: [],
    );
  }

  /// `يرجى إدخال عدد الموتى`
  String get pleaseEnterDeadCount {
    return Intl.message(
      'يرجى إدخال عدد الموتى',
      name: 'pleaseEnterDeadCount',
      desc: '',
      args: [],
    );
  }

  /// `السجل لهذا التاريخ موجود مسبقاً!`
  String get recordExistsForDate {
    return Intl.message(
      'السجل لهذا التاريخ موجود مسبقاً!',
      name: 'recordExistsForDate',
      desc: '',
      args: [],
    );
  }

  /// `خطأ في حفظ السجل`
  String get saveRecordError {
    return Intl.message(
      'خطأ في حفظ السجل',
      name: 'saveRecordError',
      desc: '',
      args: [],
    );
  }

  /// `بحث المستخدمين`
  String get userSearch {
    return Intl.message(
      'بحث المستخدمين',
      name: 'userSearch',
      desc: '',
      args: [],
    );
  }

  /// `ابحث بالاسم أو رقم الهاتف...`
  String get searchByNameOrPhone {
    return Intl.message(
      'ابحث بالاسم أو رقم الهاتف...',
      name: 'searchByNameOrPhone',
      desc: '',
      args: [],
    );
  }

  /// `الكل`
  String get all {
    return Intl.message('الكل', name: 'all', desc: '', args: []);
  }

  /// `المربين`
  String get farmers {
    return Intl.message('المربين', name: 'farmers', desc: '', args: []);
  }

  /// `الموزعين`
  String get distributors {
    return Intl.message('الموزعين', name: 'distributors', desc: '', args: []);
  }

  /// `جارٍ البحث...`
  String get searching {
    return Intl.message('جارٍ البحث...', name: 'searching', desc: '', args: []);
  }

  /// `لم يتم العثور على مستخدمين`
  String get noUsersFound {
    return Intl.message(
      'لم يتم العثور على مستخدمين',
      name: 'noUsersFound',
      desc: '',
      args: [],
    );
  }

  /// `حاول تعديل معايير البحث`
  String get tryModifyingSearchCriteria {
    return Intl.message(
      'حاول تعديل معايير البحث',
      name: 'tryModifyingSearchCriteria',
      desc: '',
      args: [],
    );
  }

  /// `إغلاق`
  String get close {
    return Intl.message('إغلاق', name: 'close', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'ar'),
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'fr'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
