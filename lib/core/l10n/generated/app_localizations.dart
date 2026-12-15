import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'ميد أركان'**
  String get appTitle;

  /// No description provided for @chooseRoleTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدد صفتك للبدء'**
  String get chooseRoleTitle;

  /// No description provided for @chooseRoleRequiredBadge.
  ///
  /// In ar, this message translates to:
  /// **'اختيار مطلوب'**
  String get chooseRoleRequiredBadge;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر صفتك المهنية للبدء في استخدام منصة ميد أركان'**
  String get chooseRoleSubtitle;

  /// No description provided for @rolePharmacistBadge.
  ///
  /// In ar, this message translates to:
  /// **'موثق بنقابة الصيادلة'**
  String get rolePharmacistBadge;

  /// No description provided for @rolePharmacistTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنا صيدلي مرخص'**
  String get rolePharmacistTitle;

  /// No description provided for @rolePharmacistSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'باحث عن إدارة صيدلية وتكليف رسمي'**
  String get rolePharmacistSubtitle;

  /// No description provided for @rolePharmacistDesc.
  ///
  /// In ar, this message translates to:
  /// **'تصفح فرص الإدارة المعتمدة مهنياً، وثّق رخصة مزاولة المهنة، وأبرم عقوداً نظامية تحفظ حقوقك المالية والمهنية.'**
  String get rolePharmacistDesc;

  /// No description provided for @rolePharmacistTagSyndicate.
  ///
  /// In ar, this message translates to:
  /// **'سجل نقابي نشط'**
  String get rolePharmacistTagSyndicate;

  /// No description provided for @rolePharmacistTagInsurance.
  ///
  /// In ar, this message translates to:
  /// **'تأمين مسؤولية'**
  String get rolePharmacistTagInsurance;

  /// No description provided for @rolePharmacistTagContract.
  ///
  /// In ar, this message translates to:
  /// **'عقد عمل مميكن'**
  String get rolePharmacistTagContract;

  /// No description provided for @rolePharmacyOwnerTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنا صاحب صيدلية'**
  String get rolePharmacyOwnerTitle;

  /// No description provided for @rolePharmacyOwnerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أبحث عن مدير صيدلية مسؤول'**
  String get rolePharmacyOwnerSubtitle;

  /// No description provided for @rolePharmacyOwnerDesc.
  ///
  /// In ar, this message translates to:
  /// **'عيّن صيادلة معتمدين لإدارة صيدليتك والتواجد المهني والتشغيلي بأمان وسرعة وبإشراف هيئة الدواء.'**
  String get rolePharmacyOwnerDesc;

  /// No description provided for @rolePharmacyOwnerTagInspection.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من التفرغ'**
  String get rolePharmacyOwnerTagInspection;

  /// No description provided for @rolePharmacyOwnerTagAvailability.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من التفرغ'**
  String get rolePharmacyOwnerTagAvailability;

  /// No description provided for @roleInternTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنا صيدلي متدرب'**
  String get roleInternTitle;

  /// No description provided for @roleInternSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أبحث عن فرص تدريب صيدلي معتمدة'**
  String get roleInternSubtitle;

  /// No description provided for @roleInternDesc.
  ///
  /// In ar, this message translates to:
  /// **'اكتسب خبرة مهنية متقدمة في صيدليات مرخصة بإشراف مباشر وتوثيق ساعات التدريب.'**
  String get roleInternDesc;

  /// No description provided for @roleInternTagPractical.
  ///
  /// In ar, this message translates to:
  /// **'تدريب عملي موثق'**
  String get roleInternTagPractical;

  /// No description provided for @roleInternTagSupervision.
  ///
  /// In ar, this message translates to:
  /// **'إشراف صيدلي مباشر'**
  String get roleInternTagSupervision;

  /// No description provided for @roleInternTagCertificate.
  ///
  /// In ar, this message translates to:
  /// **'شهادة خبرة معتمدة'**
  String get roleInternTagCertificate;

  /// No description provided for @continueButton.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueButton;

  /// No description provided for @pleaseSelectRole.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تحديد صفة واحدة على الأقل للمتابعة'**
  String get pleaseSelectRole;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لدي حساب بالفعل'**
  String get alreadyHaveAccount;

  /// No description provided for @switchLanguage.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get switchLanguage;

  /// No description provided for @phoneLoginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول بالهاتف'**
  String get phoneLoginTitle;

  /// No description provided for @phoneLoginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك المحمول المصري وكلمة السر لتسجيل الدخول'**
  String get phoneLoginSubtitle;

  /// No description provided for @phoneInputLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف المحمول'**
  String get phoneInputLabel;

  /// No description provided for @phoneInputHint.
  ///
  /// In ar, this message translates to:
  /// **'01XXXXXXXXX'**
  String get phoneInputHint;

  /// No description provided for @sendOtpButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال رمز التحقق'**
  String get sendOtpButton;

  /// No description provided for @useEmailInstead.
  ///
  /// In ar, this message translates to:
  /// **'استخدام البريد الإلكتروني بدلاً من ذلك'**
  String get useEmailInstead;

  /// No description provided for @usePhoneInstead.
  ///
  /// In ar, this message translates to:
  /// **'استخدام رقم الهاتف بدلاً من ذلك'**
  String get usePhoneInstead;

  /// No description provided for @emailLoginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول بالبريد'**
  String get emailLoginTitle;

  /// No description provided for @emailLoginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني وكلمة السر لتسجيل الدخول'**
  String get emailLoginSubtitle;

  /// No description provided for @emailInputLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get emailInputLabel;

  /// No description provided for @emailInputHint.
  ///
  /// In ar, this message translates to:
  /// **'name@example.com'**
  String get emailInputHint;

  /// No description provided for @otpVerificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get otpVerificationTitle;

  /// No description provided for @otpVerificationSubtitlePhone.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رمز التحقق المكون من 6 أرقام إلى رقمك عبر واتساب'**
  String get otpVerificationSubtitlePhone;

  /// No description provided for @otpVerificationSubtitleEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الرمز المكون من 6 أرقام المرسل إلى بريدك الإلكتروني'**
  String get otpVerificationSubtitleEmail;

  /// No description provided for @registrationOtpMethodTitle.
  ///
  /// In ar, this message translates to:
  /// **'أين تريد استلام كود التحقق؟'**
  String get registrationOtpMethodTitle;

  /// No description provided for @registrationOtpMethodSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إرسال كود مكون من 6 أرقام لتأكيد إنشاء الحساب.'**
  String get registrationOtpMethodSubtitle;

  /// No description provided for @registrationOtpWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get registrationOtpWhatsApp;

  /// No description provided for @registrationOtpWhatsAppSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الكود إلى رقم الهاتف المسجل'**
  String get registrationOtpWhatsAppSubtitle;

  /// No description provided for @registrationOtpEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get registrationOtpEmail;

  /// No description provided for @registrationOtpEmailSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الكود إلى بريدك الإلكتروني'**
  String get registrationOtpEmailSubtitle;

  /// No description provided for @emailOptionalLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني (اختياري)'**
  String get emailOptionalLabel;

  /// No description provided for @emailOptionalHint.
  ///
  /// In ar, this message translates to:
  /// **'example@email.com'**
  String get emailOptionalHint;

  /// No description provided for @emailRequiredForOtp.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريدك الإلكتروني لاستلام الكود عليه'**
  String get emailRequiredForOtp;

  /// No description provided for @accountNotFoundCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب بهذا البريد. جرّب إنشاء حساب أولًا.'**
  String get accountNotFoundCreateAccount;

  /// No description provided for @errorEmailAccountNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مسجل بهذا البريد. جرّب إنشاء حساب أولًا.'**
  String get errorEmailAccountNotFound;

  /// No description provided for @verifyButton.
  ///
  /// In ar, this message translates to:
  /// **'تحقق ومتابعة'**
  String get verifyButton;

  /// No description provided for @resendCodeButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get resendCodeButton;

  /// No description provided for @resendCountdown.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال بعد {seconds} ثانية'**
  String resendCountdown(int seconds);

  /// No description provided for @didNotReceiveCode.
  ///
  /// In ar, this message translates to:
  /// **'لم يصلك الرمز؟ جرب عبر البريد الإلكتروني'**
  String get didNotReceiveCode;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTitle;

  /// No description provided for @signedInAs.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل الدخول كـ: {identity}'**
  String signedInAs(String identity);

  /// No description provided for @signOutButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOutButton;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رغبتك في تسجيل الخروج من حسابك؟'**
  String get signOutConfirmMessage;

  /// No description provided for @retryButton.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryButton;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم هاتف محمول مصري صحيح (مثال: 010XXXXXXXX)'**
  String get errorInvalidPhone;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال بريد إلكتروني صحيح'**
  String get errorInvalidEmail;

  /// No description provided for @errorInvalidOrExpiredOtp.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غير صحيح أو منتهي الصلاحية'**
  String get errorInvalidOrExpiredOtp;

  /// No description provided for @errorRateLimit.
  ///
  /// In ar, this message translates to:
  /// **'تم تجاوز الحد المسموح من الطلبات. يرجى الانتظار لمدة دقيقة'**
  String get errorRateLimit;

  /// No description provided for @errorOtpHourlyRateLimit.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال 3 رموز خلال ساعة. حاول مرة أخرى بعد {minutes} دقيقة'**
  String errorOtpHourlyRateLimit(int minutes);

  /// No description provided for @errorSmsSendFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال الرسالة النصية. يرجى تجربة البريد الإلكتروني'**
  String get errorSmsSendFailed;

  /// No description provided for @errorEmailSendFailed.
  ///
  /// In ar, this message translates to:
  /// **'خدمة التحقق عبر البريد الإلكتروني غير متاحة حالياً. يرجى تجربة رقم الهاتف'**
  String get errorEmailSendFailed;

  /// No description provided for @unexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع، يرجى المحاولة لاحقا'**
  String get unexpectedError;

  /// No description provided for @networkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالشبكة، يرجى التحقق من اتصالك'**
  String get networkError;

  /// No description provided for @registerPharmacistTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل صيدلي'**
  String get registerPharmacistTitle;

  /// No description provided for @registerInternTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل متدرب'**
  String get registerInternTitle;

  /// No description provided for @registerOwnerTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل صاحب صيدلية'**
  String get registerOwnerTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullNameLabel;

  /// No description provided for @fullNameHintPharmacist.
  ///
  /// In ar, this message translates to:
  /// **'كما هو مدون في بطاقة النقابة (اسم رباعي)'**
  String get fullNameHintPharmacist;

  /// No description provided for @fullNameHintIntern.
  ///
  /// In ar, this message translates to:
  /// **'كما هو مدون في بطاقة الامتياز أو شهادة القيد'**
  String get fullNameHintIntern;

  /// No description provided for @phoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف المحمول'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In ar, this message translates to:
  /// **'01XXXXXXXXX'**
  String get phoneHint;

  /// No description provided for @graduationYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج'**
  String get graduationYearLabel;

  /// No description provided for @graduationYearHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 2022'**
  String get graduationYearHint;

  /// No description provided for @expectedGraduationYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج المتوقعة'**
  String get expectedGraduationYearLabel;

  /// No description provided for @expectedGraduationYearHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 2025'**
  String get expectedGraduationYearHint;

  /// No description provided for @universityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجامعة'**
  String get universityLabel;

  /// No description provided for @selectUniversity.
  ///
  /// In ar, this message translates to:
  /// **'اختر الجامعة'**
  String get selectUniversity;

  /// No description provided for @governorateLabel.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get governorateLabel;

  /// No description provided for @selectGovernorate.
  ///
  /// In ar, this message translates to:
  /// **'اختر المحافظة'**
  String get selectGovernorate;

  /// No description provided for @pharmacyNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الصيدلية'**
  String get pharmacyNameLabel;

  /// No description provided for @pharmacyNameHint.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المكتوب في ترخيص الصيدلية'**
  String get pharmacyNameHint;

  /// No description provided for @licenseHolderNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم صاحب الترخيص'**
  String get licenseHolderNameLabel;

  /// No description provided for @licenseHolderNameHint.
  ///
  /// In ar, this message translates to:
  /// **'كما هو مدون في الترخيص (اسم رباعي)'**
  String get licenseHolderNameHint;

  /// No description provided for @managerNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المدير'**
  String get managerNameLabel;

  /// No description provided for @managerNameHint.
  ///
  /// In ar, this message translates to:
  /// **'كما هو مدون في الترخيص (اسم رباعي)'**
  String get managerNameHint;

  /// No description provided for @licenseNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص'**
  String get licenseNumberLabel;

  /// No description provided for @licenseNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 12345/2020'**
  String get licenseNumberHint;

  /// No description provided for @detailedAddressLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان التفصيلي'**
  String get detailedAddressLabel;

  /// No description provided for @detailedAddressHint.
  ///
  /// In ar, this message translates to:
  /// **'الشارع، الحي، المدينة'**
  String get detailedAddressHint;

  /// No description provided for @createAccountButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccountButton;

  /// No description provided for @completeRegistrationButton.
  ///
  /// In ar, this message translates to:
  /// **'إكمال التسجيل'**
  String get completeRegistrationButton;

  /// No description provided for @searchLookupHint.
  ///
  /// In ar, this message translates to:
  /// **'بحث...'**
  String get searchLookupHint;

  /// No description provided for @validationNameMinWords.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يحتوي الاسم على 3 أجزاء على الأقل (كما في البطاقة الرسمية)'**
  String get validationNameMinWords;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم هاتف محمول مصري صحيح'**
  String get validationPhoneInvalid;

  /// No description provided for @validationYearInvalid.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال سنة صحيحة'**
  String get validationYearInvalid;

  /// No description provided for @validationRequiredField.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get validationRequiredField;

  /// No description provided for @validationLicenseInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص يجب أن يكون بين 2 و50 حرفاً (حروف وأرقام و / أو -)'**
  String get validationLicenseInvalid;

  /// No description provided for @validationAddressMinLength.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يحتوي العنوان على 10 أحرف على الأقل'**
  String get validationAddressMinLength;

  /// No description provided for @errorInvalidName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم غير صحيح، يجب أن يتكون من 3 أجزاء على الأقل ويحتوي على حروف فقط'**
  String get errorInvalidName;

  /// No description provided for @errorInvalidYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج غير صحيحة'**
  String get errorInvalidYear;

  /// No description provided for @errorInvalidLicense.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص غير صحيح'**
  String get errorInvalidLicense;

  /// No description provided for @errorInvalidAddress.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يحتوي العنوان على 10 أحرف على الأقل'**
  String get errorInvalidAddress;

  /// No description provided for @errorInvalidRole.
  ///
  /// In ar, this message translates to:
  /// **'الصفة المختارة غير صالحة'**
  String get errorInvalidRole;

  /// No description provided for @errorInvalidPharmacyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الصيدلية غير صالح'**
  String get errorInvalidPharmacyName;

  /// No description provided for @errorInvalidLicenseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص غير صالح'**
  String get errorInvalidLicenseNumber;

  /// No description provided for @errorPhoneMismatch.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف الموثق لا يتطابق مع بيانات التسجيل'**
  String get errorPhoneMismatch;

  /// No description provided for @errorUnknownReference.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة أو الجامعة المحددة غير معروفة'**
  String get errorUnknownReference;

  /// No description provided for @errorAlreadyRegistered.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف مستخدم بالفعل. سجّل الدخول بدلًا من إنشاء حساب جديد'**
  String get errorAlreadyRegistered;

  /// No description provided for @errorAccountNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد حساب مسجل برقم الهاتف هذا. أنشئ حسابًا جديدًا أولًا'**
  String get errorAccountNotFound;

  /// No description provided for @errorRegistrationFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل التسجيل، يرجى المحاولة مرة أخرى'**
  String get errorRegistrationFailed;

  /// No description provided for @errorLoadingRolesFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بيانات حسابك، يرجى إعادة المحاولة'**
  String get errorLoadingRolesFailed;

  /// No description provided for @badgeUnverified.
  ///
  /// In ar, this message translates to:
  /// **'غير موثق'**
  String get badgeUnverified;

  /// No description provided for @badgePending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get badgePending;

  /// No description provided for @badgeVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثق'**
  String get badgeVerified;

  /// No description provided for @badgeRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get badgeRejected;

  /// No description provided for @badgeUnverifiedTooltip.
  ///
  /// In ar, this message translates to:
  /// **'هويتك لم يتم التحقق منها بعد. اضغط لبدء التحقق'**
  String get badgeUnverifiedTooltip;

  /// No description provided for @badgeUnverifiedSemantics.
  ///
  /// In ar, this message translates to:
  /// **'الحساب غير موثق، اضغط لبدء التحقق من الهوية'**
  String get badgeUnverifiedSemantics;

  /// No description provided for @badgePendingSemantics.
  ///
  /// In ar, this message translates to:
  /// **'التحقق من الهوية قيد المراجعة'**
  String get badgePendingSemantics;

  /// No description provided for @badgeVerifiedSemantics.
  ///
  /// In ar, this message translates to:
  /// **'الهوية موثقة'**
  String get badgeVerifiedSemantics;

  /// No description provided for @badgeRejectedSemantics.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض التحقق من الهوية'**
  String get badgeRejectedSemantics;

  /// No description provided for @verificationStubTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من هويتك'**
  String get verificationStubTitle;

  /// No description provided for @verificationStubMessage.
  ///
  /// In ar, this message translates to:
  /// **'التحقق يبدأ من هنا'**
  String get verificationStubMessage;

  /// No description provided for @verificationStubInstruction.
  ///
  /// In ar, this message translates to:
  /// **'سيكون التحقق الكامل من الهوية متاحاً في تحديث قادم'**
  String get verificationStubInstruction;

  /// No description provided for @profileLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل ملفك الشخصي، يرجى إعادة المحاولة'**
  String get profileLoadFailed;

  /// No description provided for @welcomeBack.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً بعودتك'**
  String get welcomeBack;

  /// No description provided for @helloUser.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، {name}'**
  String helloUser(String name);

  /// No description provided for @lookupLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل القائمة. اضغط لإعادة المحاولة'**
  String get lookupLoadFailed;

  /// No description provided for @noResultsFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResultsFound;

  /// No description provided for @verificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق الهوية المهنية'**
  String get verificationTitle;

  /// No description provided for @verificationStepCounter.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {current} من {total}: {title}'**
  String verificationStepCounter(int current, int total, String title);

  /// No description provided for @verificationBadgeVerified.
  ///
  /// In ar, this message translates to:
  /// **'توثيق معتمد'**
  String get verificationBadgeVerified;

  /// No description provided for @verificationStep1Title.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والمتطلبات'**
  String get verificationStep1Title;

  /// No description provided for @verificationIntroCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'متطلبات توثيق الحساب'**
  String get verificationIntroCardTitle;

  /// No description provided for @verificationIntroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'للتحقق من هويتك المهنية وتفعيل صلاحيات نشر الوظائف والتقديم عليها، يرجى تجهيز الآتي:'**
  String get verificationIntroSubtitle;

  /// No description provided for @verificationReqDocument.
  ///
  /// In ar, this message translates to:
  /// **'أصل بطاقة مزاولة المهنة أو كارنيه النقابة الساري'**
  String get verificationReqDocument;

  /// No description provided for @verificationReqSelfie.
  ///
  /// In ar, this message translates to:
  /// **'صورة شخصية (سيلفي) مع حمل البطاقة والورقة المدون بها كود الأمان'**
  String get verificationReqSelfie;

  /// No description provided for @verificationReqSecurity.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة سرية ومشفرة، وتُحذف ملفات الهوية فور الانتهاء من التدقيق'**
  String get verificationReqSecurity;

  /// No description provided for @verificationConsentTitle.
  ///
  /// In ar, this message translates to:
  /// **'إقرار الموافقة والخصوصية'**
  String get verificationConsentTitle;

  /// No description provided for @verificationConsentLabel.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على جمع ومراجعة مستندات الهوية للتحقق المهني وفقاً لسياسة الخصوصية.'**
  String get verificationConsentLabel;

  /// No description provided for @verificationPrivacyLink.
  ///
  /// In ar, this message translates to:
  /// **'الاطلاع على سياسة الخصوصية وحماية البيانات'**
  String get verificationPrivacyLink;

  /// No description provided for @verificationPrivacyDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية ومعالجة البيانات'**
  String get verificationPrivacyDialogTitle;

  /// No description provided for @verificationPrivacyDialogContent.
  ///
  /// In ar, this message translates to:
  /// **'تُجمع مستندات التوثيق بغرض التحقق من الممارسة المهنية والتراخيص الصيدلية فقط. يتم تخزين الملفات بشكل آمن ومشفر في سحابة خاصة، ولا يمكن للعامة الوصول إليها. فور اتخاذ القرار بشأن طلب التوثيق، يتم حذف ملفات الصور بالكامل وفقاً للوائح حماية البيانات.'**
  String get verificationPrivacyDialogContent;

  /// No description provided for @verificationContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get verificationContinue;

  /// No description provided for @verificationNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get verificationNext;

  /// No description provided for @verificationStep2Title.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الهوية والترخيص'**
  String get verificationStep2Title;

  /// No description provided for @verificationPractitionerCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الممارس الصيدلي'**
  String get verificationPractitionerCardTitle;

  /// No description provided for @verificationPractitionerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المسجل في المنظومة'**
  String get verificationPractitionerSubtitle;

  /// No description provided for @verificationDocTypeCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'نوع وثيقة التوثيق'**
  String get verificationDocTypeCardTitle;

  /// No description provided for @verificationDocTypeSyndicateCard.
  ///
  /// In ar, this message translates to:
  /// **'كارنيه نقابة الصيادلة'**
  String get verificationDocTypeSyndicateCard;

  /// No description provided for @verificationDocTypeInternCard.
  ///
  /// In ar, this message translates to:
  /// **'كارنيه طالب امتياز'**
  String get verificationDocTypeInternCard;

  /// No description provided for @verificationDocTypeEnrollmentCert.
  ///
  /// In ar, this message translates to:
  /// **'شهادة قيد وتدريب'**
  String get verificationDocTypeEnrollmentCert;

  /// No description provided for @verificationLicenseCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الترخيص والقيد النقابي'**
  String get verificationLicenseCardTitle;

  /// No description provided for @verificationRegistrationNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد أو الترخيص النقابي'**
  String get verificationRegistrationNumberLabel;

  /// No description provided for @verificationRegistrationNumberHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم القيد المطبوع على الكارنيه'**
  String get verificationRegistrationNumberHint;

  /// No description provided for @verificationRegistrationNumberSublabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم المدون بسجلات النقابة العامة للصيادلة'**
  String get verificationRegistrationNumberSublabel;

  /// No description provided for @verificationSyndicateBranchLabel.
  ///
  /// In ar, this message translates to:
  /// **'النقابة الفرعية'**
  String get verificationSyndicateBranchLabel;

  /// No description provided for @verificationSyndicateBranchHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر النقابة الفرعية التابع لها'**
  String get verificationSyndicateBranchHint;

  /// No description provided for @verificationSearchBranches.
  ///
  /// In ar, this message translates to:
  /// **'البحث في النقابات الفرعية'**
  String get verificationSearchBranches;

  /// No description provided for @verificationSearchBranchesHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم النقابة أو المحافظة'**
  String get verificationSearchBranchesHint;

  /// No description provided for @verificationNoBranchesFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نقابات مطابقة للبحث'**
  String get verificationNoBranchesFound;

  /// No description provided for @verificationCardExpiryLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ انتهاء الكارنيه'**
  String get verificationCardExpiryLabel;

  /// No description provided for @verificationCardExpiryHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر تاريخ انتهاء الصلاحية'**
  String get verificationCardExpiryHint;

  /// No description provided for @verificationExpiryYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج أو انتهاء القيد'**
  String get verificationExpiryYearLabel;

  /// No description provided for @verificationExpiryYearHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سنة التخرج (مثال: 2026)'**
  String get verificationExpiryYearHint;

  /// No description provided for @verificationDetailsConsentLabel.
  ///
  /// In ar, this message translates to:
  /// **'أقر بصحة البيانات المدخلة ومطابقتها للمستندات الرسمية'**
  String get verificationDetailsConsentLabel;

  /// No description provided for @verificationSubmitting.
  ///
  /// In ar, this message translates to:
  /// **'جاري الحفظ...'**
  String get verificationSubmitting;

  /// No description provided for @verificationStep3Title.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق الأمني'**
  String get verificationStep3Title;

  /// No description provided for @verificationCodeCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق الحيوي'**
  String get verificationCodeCardTitle;

  /// No description provided for @verificationCodeInstruction.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هذا الكود بوضوح وبخط كبير على ورقة بيضاء، واحملها بجوار وجهك وبطاقتك أثناء التقاط الصورة الشخصية (السيلفي).'**
  String get verificationCodeInstruction;

  /// No description provided for @verificationCodeExpiryNotice.
  ///
  /// In ar, this message translates to:
  /// **'صلاحية الكود تنتهي خلال:'**
  String get verificationCodeExpiryNotice;

  /// No description provided for @verificationCodeExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الكود، يرجى طلب كود جديد'**
  String get verificationCodeExpired;

  /// No description provided for @verificationCodeRenewButton.
  ///
  /// In ar, this message translates to:
  /// **'طلب كود جديد'**
  String get verificationCodeRenewButton;

  /// No description provided for @verificationContinueToPhotos.
  ///
  /// In ar, this message translates to:
  /// **'متابعة لالتقاط المستندات'**
  String get verificationContinueToPhotos;

  /// No description provided for @verificationBackToDetails.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع لتعديل البيانات'**
  String get verificationBackToDetails;

  /// No description provided for @verificationStep4Title.
  ///
  /// In ar, this message translates to:
  /// **'تصوير ورفع المستندات'**
  String get verificationStep4Title;

  /// No description provided for @verificationCaptureCardTitle.
  ///
  /// In ar, this message translates to:
  /// **'المستندات المطلوبة للتوثيق'**
  String get verificationCaptureCardTitle;

  /// No description provided for @verificationCaptureInstruction.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من وضوح الصورة وتجنب الانعكاسات الضوئية، وتأكد من وضوح كود التحقق في الصورة الشخصية.'**
  String get verificationCaptureInstruction;

  /// No description provided for @verificationSlotCardFront.
  ///
  /// In ar, this message translates to:
  /// **'الوجه الأمامي للبطاقة'**
  String get verificationSlotCardFront;

  /// No description provided for @verificationSlotCardFrontDesc.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة للوجه الأمامي لكارنيه النقابة'**
  String get verificationSlotCardFrontDesc;

  /// No description provided for @verificationSlotCardBack.
  ///
  /// In ar, this message translates to:
  /// **'الوجه الخلفي للبطاقة'**
  String get verificationSlotCardBack;

  /// No description provided for @verificationSlotCardBackDesc.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة للوجه الخلفي لكارنيه النقابة'**
  String get verificationSlotCardBackDesc;

  /// No description provided for @verificationSlotSelfie.
  ///
  /// In ar, this message translates to:
  /// **'صورة سيلفي مع الكود والبطاقة'**
  String get verificationSlotSelfie;

  /// No description provided for @verificationSlotSelfieDesc.
  ///
  /// In ar, this message translates to:
  /// **'احمل الورقة المدون بها الكود وبطاقتك بجوار وجهك'**
  String get verificationSlotSelfieDesc;

  /// No description provided for @verificationSlotCertificate.
  ///
  /// In ar, this message translates to:
  /// **'شهادة القيد والتسجيل'**
  String get verificationSlotCertificate;

  /// No description provided for @verificationSlotCertificateDesc.
  ///
  /// In ar, this message translates to:
  /// **'صورة رسمية واضحة لأصل شهادة القيد'**
  String get verificationSlotCertificateDesc;

  /// No description provided for @verificationActionCapture.
  ///
  /// In ar, this message translates to:
  /// **'التقاط الصورة'**
  String get verificationActionCapture;

  /// No description provided for @verificationCameraUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الكاميرا غير متاحة. تحقق من إذن الكاميرا وحاول مجددًا.'**
  String get verificationCameraUnavailable;

  /// No description provided for @verificationSelfieStartInstruction.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بالسيلفي. سيتولد كود جديد عند فتح الكاميرا، وبعدها يمكنك تصوير باقي المستندات.'**
  String get verificationSelfieStartInstruction;

  /// No description provided for @verificationSelfiePaperInstruction.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هذا الكود على ورقة بيضاء، وامسك الورقة والكارنيه بجانب وجهك بحيث يظهران بوضوح.'**
  String get verificationSelfiePaperInstruction;

  /// No description provided for @verificationSessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية كود التوثيق'**
  String get verificationSessionExpired;

  /// No description provided for @verificationSessionExpiredDetails.
  ///
  /// In ar, this message translates to:
  /// **'ولّد كودًا جديدًا والتقط السيلفي مرة أخرى. ستحتاج أيضًا إلى رفع كل المستندات من جديد للجلسة الجديدة.'**
  String get verificationSessionExpiredDetails;

  /// No description provided for @verificationUploadDenied.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الرفع. تحقق من الاتصال وتسجيل الدخول ثم حاول مجددًا. إذا استمرت المشكلة، تواصل مع الدعم.'**
  String get verificationUploadDenied;

  /// No description provided for @verificationImageTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'حجم الصورة كبير جدًا. التقطها مرة أخرى وحاول مجددًا.'**
  String get verificationImageTooLarge;

  /// No description provided for @verificationActionRetake.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الالتقاط'**
  String get verificationActionRetake;

  /// No description provided for @verificationActionUpload.
  ///
  /// In ar, this message translates to:
  /// **'رفع المستند'**
  String get verificationActionUpload;

  /// No description provided for @verificationSlotUploaded.
  ///
  /// In ar, this message translates to:
  /// **'تم الرفع بنجاح'**
  String get verificationSlotUploaded;

  /// No description provided for @verificationUploadTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى'**
  String get verificationUploadTryAgain;

  /// No description provided for @verificationSlotUploading.
  ///
  /// In ar, this message translates to:
  /// **'جاري الرفع...'**
  String get verificationSlotUploading;

  /// No description provided for @verificationSubmitButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال طلب التوثيق'**
  String get verificationSubmitButton;

  /// No description provided for @verificationStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'حالة طلب التوثيق'**
  String get verificationStatusTitle;

  /// No description provided for @verificationStatusPendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبك قيد المراجعة والتدقيق'**
  String get verificationStatusPendingTitle;

  /// No description provided for @verificationStatusPendingDesc.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام مستندات التوثيق بنجاح وهي قيد الفحص من قبل الإدارة لضمان سلامة التراخيص المهنية. يستغرق التدقيق عادةً ما يصل إلى 24 ساعة عمل.'**
  String get verificationStatusPendingDesc;

  /// No description provided for @verificationStatusRejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم قبول طلب التوثيق'**
  String get verificationStatusRejectedTitle;

  /// No description provided for @verificationStatusRejectedDesc.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من المستندات المقدمة أو انتهت صلاحيتها. يرجى مراجعة البيانات وتقديم طلب جديد.'**
  String get verificationStatusRejectedDesc;

  /// No description provided for @verificationStatusResubmitTitle.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب إعادة تقديم المستندات'**
  String get verificationStatusResubmitTitle;

  /// No description provided for @verificationStatusResubmitDesc.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إعادة التقاط بعض المستندات لتكون أكثر وضوحاً وفقاً لتعليمات التدقيق.'**
  String get verificationStatusResubmitDesc;

  /// No description provided for @verificationStatusRestartButton.
  ///
  /// In ar, this message translates to:
  /// **'بدء التقديم من جديد'**
  String get verificationStatusRestartButton;

  /// No description provided for @verificationBackToHome.
  ///
  /// In ar, this message translates to:
  /// **'العودة للرئيسية'**
  String get verificationBackToHome;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @adminReviewEntry.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الإدارة'**
  String get adminReviewEntry;

  /// No description provided for @adminReviewEntrySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة طلبات توثيق الهوية المعلقة'**
  String get adminReviewEntrySubtitle;

  /// No description provided for @adminGateLoading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من الوصول الآمن'**
  String get adminGateLoading;

  /// No description provided for @adminGateErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوصول الآمن غير متاح'**
  String get adminGateErrorTitle;

  /// No description provided for @adminGateErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الاتصال ثم حاول مرة أخرى.'**
  String get adminGateErrorBody;

  /// No description provided for @adminQueueTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة طلبات التوثيق'**
  String get adminQueueTitle;

  /// No description provided for @adminQueuePractitionersTab.
  ///
  /// In ar, this message translates to:
  /// **'الممارسون'**
  String get adminQueuePractitionersTab;

  /// No description provided for @adminQueuePharmaciesTab.
  ///
  /// In ar, this message translates to:
  /// **'الصيدليات'**
  String get adminQueuePharmaciesTab;

  /// No description provided for @adminQueueEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات للمراجعة'**
  String get adminQueueEmptyTitle;

  /// No description provided for @adminQueueEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر طلبات التوثيق الجديدة هنا.'**
  String get adminQueueEmptyBody;

  /// No description provided for @adminQueueLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قائمة المراجعة. حاول مرة أخرى.'**
  String get adminQueueLoadError;

  /// No description provided for @adminQueueLoadMoreError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المزيد من الطلبات.'**
  String get adminQueueLoadMoreError;

  /// No description provided for @adminClaimedByOther.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة بواسطة مشرف آخر'**
  String get adminClaimedByOther;

  /// No description provided for @adminDuplicateClaims.
  ///
  /// In ar, this message translates to:
  /// **'رقم مطابق في طلبات أخرى'**
  String get adminDuplicateClaims;

  /// No description provided for @adminNumberAlreadyVerified.
  ///
  /// In ar, this message translates to:
  /// **'الرقم موثق لحساب آخر'**
  String get adminNumberAlreadyVerified;

  /// No description provided for @adminPharmacyQueueEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات صيدليات'**
  String get adminPharmacyQueueEmptyTitle;

  /// No description provided for @adminPharmacyQueueEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر طلبات توثيق الصيدليات الجديدة هنا.'**
  String get adminPharmacyQueueEmptyBody;

  /// No description provided for @adminPharmacyQueueLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل قائمة مراجعة الصيدليات. حاول مرة أخرى.'**
  String get adminPharmacyQueueLoadError;

  /// No description provided for @adminPharmacyQueueSecondary.
  ///
  /// In ar, this message translates to:
  /// **'{relation} · {time}'**
  String adminPharmacyQueueSecondary(String relation, String time);

  /// No description provided for @adminPharmacyDuplicateClaims.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مطالبة واحدة مطابقة} =2{مطالبتان متطابقتان} few{{count} مطالبات مطابقة} other{{count} مطالبة مطابقة}}'**
  String adminPharmacyDuplicateClaims(int count);

  /// No description provided for @adminPharmacyLicenseAlreadyVerified.
  ///
  /// In ar, this message translates to:
  /// **'الترخيص موثق بالفعل'**
  String get adminPharmacyLicenseAlreadyVerified;

  /// No description provided for @adminKindPharmacist.
  ///
  /// In ar, this message translates to:
  /// **'صيدلي'**
  String get adminKindPharmacist;

  /// No description provided for @adminKindIntern.
  ///
  /// In ar, this message translates to:
  /// **'طالب امتياز'**
  String get adminKindIntern;

  /// No description provided for @adminQueueSecondary.
  ///
  /// In ar, this message translates to:
  /// **'{kind} · {time}'**
  String adminQueueSecondary(String kind, String time);

  /// No description provided for @adminSubmittedNow.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الآن'**
  String get adminSubmittedNow;

  /// No description provided for @adminSubmittedMinutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل منذ {count, plural, =1{دقيقة واحدة} =2{دقيقتين} few{{count} دقائق} other{{count} دقيقة}}'**
  String adminSubmittedMinutesAgo(int count);

  /// No description provided for @adminSubmittedHoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل منذ {count, plural, =1{ساعة واحدة} =2{ساعتين} few{{count} ساعات} other{{count} ساعة}}'**
  String adminSubmittedHoursAgo(int count);

  /// No description provided for @adminSubmittedDaysAgo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل منذ {count, plural, =1{يوم واحد} =2{يومين} few{{count} أيام} other{{count} يومًا}}'**
  String adminSubmittedDaysAgo(int count);

  /// No description provided for @adminMfaTitle.
  ///
  /// In ar, this message translates to:
  /// **'وصول الإدارة الآمن'**
  String get adminMfaTitle;

  /// No description provided for @adminMfaIntro.
  ///
  /// In ar, this message translates to:
  /// **'أكمل الخطوات التالية قبل مراجعة مستندات الهوية.'**
  String get adminMfaIntro;

  /// No description provided for @adminMfaStepOne.
  ///
  /// In ar, this message translates to:
  /// **'1. أضف الحساب إلى تطبيق المصادقة'**
  String get adminMfaStepOne;

  /// No description provided for @adminMfaStepOneExisting.
  ///
  /// In ar, this message translates to:
  /// **'1. افتح تطبيق المصادقة'**
  String get adminMfaStepOneExisting;

  /// No description provided for @adminMfaSecretLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز الإعداد اليدوي'**
  String get adminMfaSecretLabel;

  /// No description provided for @adminMfaSecretHelp.
  ///
  /// In ar, this message translates to:
  /// **'أدخل هذا الرمز يدويًا واحتفظ به بسرية.'**
  String get adminMfaSecretHelp;

  /// No description provided for @adminMfaCopySecret.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرمز'**
  String get adminMfaCopySecret;

  /// No description provided for @adminMfaSecretCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الرمز. ستُمسح الحافظة قريبًا.'**
  String get adminMfaSecretCopied;

  /// No description provided for @adminMfaStepTwo.
  ///
  /// In ar, this message translates to:
  /// **'2. أدخل الرمز الحالي المكون من 6 أرقام'**
  String get adminMfaStepTwo;

  /// No description provided for @adminMfaVerify.
  ///
  /// In ar, this message translates to:
  /// **'تحقق وافتح قائمة المراجعة'**
  String get adminMfaVerify;

  /// No description provided for @adminMfaInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقبل الرمز. أدخل أحدث رمز وحاول مرة أخرى.'**
  String get adminMfaInvalidCode;

  /// No description provided for @adminMfaRateLimit.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.'**
  String get adminMfaRateLimit;

  /// No description provided for @adminMfaOffline.
  ///
  /// In ar, this message translates to:
  /// **'يبدو أنك غير متصل. أعد الاتصال وحاول مرة أخرى.'**
  String get adminMfaOffline;

  /// No description provided for @adminMfaError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تجهيز الوصول الآمن. حاول مرة أخرى.'**
  String get adminMfaError;

  /// No description provided for @adminReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة طلب التوثيق'**
  String get adminReviewTitle;

  /// No description provided for @adminPharmacyReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة توثيق الصيدلية'**
  String get adminPharmacyReviewTitle;

  /// No description provided for @adminPharmacySnapshotTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الصيدلية المقدمة'**
  String get adminPharmacySnapshotTitle;

  /// No description provided for @adminPharmacySnapshotExpand.
  ///
  /// In ar, this message translates to:
  /// **'عرض البيانات المقدمة'**
  String get adminPharmacySnapshotExpand;

  /// No description provided for @adminPharmacySnapshotCollapse.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء البيانات المقدمة'**
  String get adminPharmacySnapshotCollapse;

  /// No description provided for @adminPharmacyNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الصيدلية'**
  String get adminPharmacyNameLabel;

  /// No description provided for @adminPharmacyLicenseHolderLabel.
  ///
  /// In ar, this message translates to:
  /// **'صاحب الترخيص'**
  String get adminPharmacyLicenseHolderLabel;

  /// No description provided for @adminPharmacyManagerLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدير'**
  String get adminPharmacyManagerLabel;

  /// No description provided for @adminPharmacyLicenseNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص'**
  String get adminPharmacyLicenseNumberLabel;

  /// No description provided for @adminPharmacyGovernorateLabel.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get adminPharmacyGovernorateLabel;

  /// No description provided for @adminPharmacyAddressLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get adminPharmacyAddressLabel;

  /// No description provided for @adminPharmacyApplicantNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم مقدم الطلب'**
  String get adminPharmacyApplicantNameLabel;

  /// No description provided for @adminPharmacyApplicantRelationLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفة مقدم الطلب'**
  String get adminPharmacyApplicantRelationLabel;

  /// No description provided for @adminPharmacyApplicantIdTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع إثبات الهوية'**
  String get adminPharmacyApplicantIdTypeLabel;

  /// No description provided for @adminPharmacyRelationLicenseHolder.
  ///
  /// In ar, this message translates to:
  /// **'صاحب الترخيص'**
  String get adminPharmacyRelationLicenseHolder;

  /// No description provided for @adminPharmacyRelationManager.
  ///
  /// In ar, this message translates to:
  /// **'المدير'**
  String get adminPharmacyRelationManager;

  /// No description provided for @adminPharmacyRelationLesseePartner.
  ///
  /// In ar, this message translates to:
  /// **'مستأجر أو شريك'**
  String get adminPharmacyRelationLesseePartner;

  /// No description provided for @adminPharmacyIdSyndicateCard.
  ///
  /// In ar, this message translates to:
  /// **'كارنيه النقابة'**
  String get adminPharmacyIdSyndicateCard;

  /// No description provided for @adminPharmacyIdNationalId.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة الرقم القومي'**
  String get adminPharmacyIdNationalId;

  /// No description provided for @adminRequestDetails.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المقدمة'**
  String get adminRequestDetails;

  /// No description provided for @adminLabelName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get adminLabelName;

  /// No description provided for @adminLabelKind.
  ///
  /// In ar, this message translates to:
  /// **'الصفة'**
  String get adminLabelKind;

  /// No description provided for @adminLabelDocument.
  ///
  /// In ar, this message translates to:
  /// **'المستند'**
  String get adminLabelDocument;

  /// No description provided for @adminLabelRegistration.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد'**
  String get adminLabelRegistration;

  /// No description provided for @adminLabelBranch.
  ///
  /// In ar, this message translates to:
  /// **'النقابة الفرعية'**
  String get adminLabelBranch;

  /// No description provided for @adminLabelExpiry.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء'**
  String get adminLabelExpiry;

  /// No description provided for @adminValueUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get adminValueUnavailable;

  /// No description provided for @adminChallengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق الظاهر في السيلفي'**
  String get adminChallengeTitle;

  /// No description provided for @adminEvidenceTitle.
  ///
  /// In ar, this message translates to:
  /// **'المستندات والصور'**
  String get adminEvidenceTitle;

  /// No description provided for @adminEvidenceLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل هذه الصورة.'**
  String get adminEvidenceLoadError;

  /// No description provided for @adminEvidenceRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تحميل الصورة'**
  String get adminEvidenceRetry;

  /// No description provided for @adminEvidenceZoom.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لفحص الصورة'**
  String get adminEvidenceZoom;

  /// No description provided for @adminPharmacyChallengeTitle.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق المكتوب بخط اليد على الواجهة'**
  String get adminPharmacyChallengeTitle;

  /// No description provided for @adminPharmacyEvidenceIdFront.
  ///
  /// In ar, this message translates to:
  /// **'وجه إثبات هوية مقدم الطلب'**
  String get adminPharmacyEvidenceIdFront;

  /// No description provided for @adminPharmacyEvidenceIdBack.
  ///
  /// In ar, this message translates to:
  /// **'ظهر إثبات هوية مقدم الطلب'**
  String get adminPharmacyEvidenceIdBack;

  /// No description provided for @adminPharmacyEvidenceLicense.
  ///
  /// In ar, this message translates to:
  /// **'ترخيص الصيدلية'**
  String get adminPharmacyEvidenceLicense;

  /// No description provided for @adminPharmacyEvidenceFacade.
  ///
  /// In ar, this message translates to:
  /// **'واجهة الصيدلية'**
  String get adminPharmacyEvidenceFacade;

  /// No description provided for @adminPharmacyEvidenceAuthorization.
  ///
  /// In ar, this message translates to:
  /// **'مستند التفويض'**
  String get adminPharmacyEvidenceAuthorization;

  /// No description provided for @adminLeaseRemaining.
  ///
  /// In ar, this message translates to:
  /// **'جلسة المراجعة: متبقي {time}'**
  String adminLeaseRemaining(String time);

  /// No description provided for @adminLeaseEnding.
  ///
  /// In ar, this message translates to:
  /// **'جلسة المراجعة تنتهي قريبًا: {time}'**
  String adminLeaseEnding(String time);

  /// No description provided for @adminLeaseExpiredTitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة المراجعة'**
  String get adminLeaseExpiredTitle;

  /// No description provided for @adminLeaseExpiredBody.
  ///
  /// In ar, this message translates to:
  /// **'تابع للمطالبة بالطلب مرة أخرى وإعادة تحميل مستنداته.'**
  String get adminLeaseExpiredBody;

  /// No description provided for @adminLeaseContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة المراجعة'**
  String get adminLeaseContinue;

  /// No description provided for @adminChecklistTitle.
  ///
  /// In ar, this message translates to:
  /// **'قائمة التحقق'**
  String get adminChecklistTitle;

  /// No description provided for @adminCheckName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطابق للبطاقة'**
  String get adminCheckName;

  /// No description provided for @adminCheckNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد مطابق'**
  String get adminCheckNumber;

  /// No description provided for @adminCheckPhotos.
  ///
  /// In ar, this message translates to:
  /// **'الصور متطابقة مع بعضها'**
  String get adminCheckPhotos;

  /// No description provided for @adminCheckCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود صحيح ومكتوب بخط اليد'**
  String get adminCheckCode;

  /// No description provided for @adminCheckGenuine.
  ///
  /// In ar, this message translates to:
  /// **'المستند أصلي وغير معدل'**
  String get adminCheckGenuine;

  /// No description provided for @adminPharmacyCheckApplicantName.
  ///
  /// In ar, this message translates to:
  /// **'اسم مقدم الطلب مطابق تمامًا لإثبات الهوية'**
  String get adminPharmacyCheckApplicantName;

  /// No description provided for @adminPharmacyCheckIdentity.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الهوية أصلي والصور متسقة'**
  String get adminPharmacyCheckIdentity;

  /// No description provided for @adminPharmacyCheckLicense.
  ///
  /// In ar, this message translates to:
  /// **'الترخيص مطابق لاسم الصيدلية ورقم الترخيص والمحافظة المقدمة'**
  String get adminPharmacyCheckLicense;

  /// No description provided for @adminPharmacyCheckRelation.
  ///
  /// In ar, this message translates to:
  /// **'صفة مقدم الطلب مدعومة بالترخيص أو مستند التفويض'**
  String get adminPharmacyCheckRelation;

  /// No description provided for @adminPharmacyCheckFacade.
  ///
  /// In ar, this message translates to:
  /// **'الواجهة مطابقة للصيدلية وتظهر كود التحقق الصحيح بخط اليد'**
  String get adminPharmacyCheckFacade;

  /// No description provided for @adminApprove.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get adminApprove;

  /// No description provided for @adminApproveDisabledHelp.
  ///
  /// In ar, this message translates to:
  /// **'أكمل عناصر التحقق الخمسة قبل القبول.'**
  String get adminApproveDisabledHelp;

  /// No description provided for @adminPharmacyApproveDisabledHelp.
  ///
  /// In ar, this message translates to:
  /// **'أكمل عناصر تحقق الصيدلية الخمسة قبل القبول.'**
  String get adminPharmacyApproveDisabledHelp;

  /// No description provided for @adminRequestResubmission.
  ///
  /// In ar, this message translates to:
  /// **'طلب إعادة التقديم'**
  String get adminRequestResubmission;

  /// No description provided for @adminReject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get adminReject;

  /// No description provided for @adminChooseReason.
  ///
  /// In ar, this message translates to:
  /// **'اختر السبب'**
  String get adminChooseReason;

  /// No description provided for @adminConfirmDecision.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد القرار'**
  String get adminConfirmDecision;

  /// No description provided for @adminConfirmApprove.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد قبول طلب التوثيق؟'**
  String get adminConfirmApprove;

  /// No description provided for @adminConfirmResubmit.
  ///
  /// In ar, this message translates to:
  /// **'هل تطلب من المستخدم تقديم مستندات جديدة للسبب المحدد؟'**
  String get adminConfirmResubmit;

  /// No description provided for @adminConfirmReject.
  ///
  /// In ar, this message translates to:
  /// **'هل ترفض الطلب للسبب المحدد؟'**
  String get adminConfirmReject;

  /// No description provided for @adminDecisionSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ قرار المراجعة.'**
  String get adminDecisionSuccess;

  /// No description provided for @adminPharmacyDecisionSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ قرار مراجعة الصيدلية.'**
  String get adminPharmacyDecisionSuccess;

  /// No description provided for @adminPharmacyApproveWarningTitle.
  ///
  /// In ar, this message translates to:
  /// **'راجع تحذير تكرار الترخيص'**
  String get adminPharmacyApproveWarningTitle;

  /// No description provided for @adminPharmacyApproveVerifiedWarning.
  ///
  /// In ar, this message translates to:
  /// **'يوجد مالك آخر لديه هذا الترخيص موثق بالفعل في هذه المحافظة.'**
  String get adminPharmacyApproveVerifiedWarning;

  /// No description provided for @adminPharmacyApproveDuplicateWarning.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{توجد مطالبة أخرى معلقة أو موثقة لهذا الترخيص.} =2{توجد مطالبتان أخريان معلقتان أو موثقتان لهذا الترخيص.} few{توجد {count} مطالبات أخرى معلقة أو موثقة لهذا الترخيص.} other{توجد {count} مطالبة أخرى معلقة أو موثقة لهذا الترخيص.}}'**
  String adminPharmacyApproveDuplicateWarning(int count);

  /// No description provided for @adminPharmacyApproveWarningBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك المتابعة، لكن الخادم يتخذ القرار النهائي وقد يرفض القبول.'**
  String get adminPharmacyApproveWarningBody;

  /// No description provided for @adminClaimConflict.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب قيد المراجعة بواسطة مشرف آخر.'**
  String get adminClaimConflict;

  /// No description provided for @adminOwnRequest.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك مراجعة طلب التوثيق الخاص بك.'**
  String get adminOwnRequest;

  /// No description provided for @adminReturnQueue.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى القائمة'**
  String get adminReturnQueue;

  /// No description provided for @adminReasonNameMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الاسم غير مطابق'**
  String get adminReasonNameMismatch;

  /// No description provided for @adminReasonNumberMismatch.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد غير مطابق'**
  String get adminReasonNumberMismatch;

  /// No description provided for @adminReasonPhotoMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الصور غير متطابقة'**
  String get adminReasonPhotoMismatch;

  /// No description provided for @adminReasonCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق غير صحيح'**
  String get adminReasonCodeInvalid;

  /// No description provided for @adminReasonDocumentUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'المستند غير مقروء'**
  String get adminReasonDocumentUnreadable;

  /// No description provided for @adminReasonDocumentSuspicious.
  ///
  /// In ar, this message translates to:
  /// **'يبدو أن المستند معدل'**
  String get adminReasonDocumentSuspicious;

  /// No description provided for @adminReasonDocumentExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية المستند'**
  String get adminReasonDocumentExpired;

  /// No description provided for @adminReasonApplicantMismatch.
  ///
  /// In ar, this message translates to:
  /// **'هوية مقدم الطلب أو صفته غير مطابقة'**
  String get adminReasonApplicantMismatch;

  /// No description provided for @adminReasonLicenseMismatch.
  ///
  /// In ar, this message translates to:
  /// **'بيانات ترخيص الصيدلية غير مطابقة'**
  String get adminReasonLicenseMismatch;

  /// No description provided for @adminReasonFacadeMismatch.
  ///
  /// In ar, this message translates to:
  /// **'واجهة الصيدلية غير مطابقة'**
  String get adminReasonFacadeMismatch;

  /// No description provided for @adminReasonAuthorizationMissing.
  ///
  /// In ar, this message translates to:
  /// **'مستند التفويض مفقود أو غير صالح'**
  String get adminReasonAuthorizationMissing;

  /// No description provided for @adminReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'مشكلة أخرى في التحقق'**
  String get adminReasonOther;

  /// No description provided for @adminErrorForbidden.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة الإدارة الآمنة. تحقق مرة أخرى للمتابعة.'**
  String get adminErrorForbidden;

  /// No description provided for @adminErrorRequestNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا الطلب متاحًا.'**
  String get adminErrorRequestNotFound;

  /// No description provided for @adminErrorInvalidState.
  ///
  /// In ar, this message translates to:
  /// **'تغيرت حالة هذا الطلب. ارجع إلى القائمة.'**
  String get adminErrorInvalidState;

  /// No description provided for @adminErrorNotClaimed.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلسة المراجعة. تابع للمطالبة بالطلب مرة أخرى.'**
  String get adminErrorNotClaimed;

  /// No description provided for @adminErrorInvalidDecision.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال القرار. حاول مرة أخرى.'**
  String get adminErrorInvalidDecision;

  /// No description provided for @adminErrorInvalidReason.
  ///
  /// In ar, this message translates to:
  /// **'اختر سببًا صالحًا وحاول مرة أخرى.'**
  String get adminErrorInvalidReason;

  /// No description provided for @adminErrorNumberTaken.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد موثق بالفعل لحساب آخر.'**
  String get adminErrorNumberTaken;

  /// No description provided for @adminErrorInvalidExpiry.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ صلاحية المستند لم يعد صالحًا.'**
  String get adminErrorInvalidExpiry;

  /// No description provided for @adminErrorLicenseTaken.
  ///
  /// In ar, this message translates to:
  /// **'يوجد مالك آخر لديه هذا الترخيص موثق بالفعل في هذه المحافظة. ارفض بسبب عدم تطابق الترخيص أو الاشتباه في المستند إذا كانت الأدلة تدعم ذلك.'**
  String get adminErrorLicenseTaken;

  /// No description provided for @adminErrorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الإجراء. حاول مرة أخرى.'**
  String get adminErrorGeneric;

  /// No description provided for @verificationReasonTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي حدث'**
  String get verificationReasonTitle;

  /// No description provided for @verificationReasonNameMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المقدم غير مطابق للمستند.'**
  String get verificationReasonNameMismatch;

  /// No description provided for @verificationReasonNumberMismatch.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد غير مطابق للمستند.'**
  String get verificationReasonNumberMismatch;

  /// No description provided for @verificationReasonPhotoMismatch.
  ///
  /// In ar, this message translates to:
  /// **'تعذر مطابقة الصور المقدمة.'**
  String get verificationReasonPhotoMismatch;

  /// No description provided for @verificationReasonCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'كود التحقق المكتوب غير موجود أو غير صحيح.'**
  String get verificationReasonCodeInvalid;

  /// No description provided for @verificationReasonDocumentUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'المستند غير واضح بما يكفي للمراجعة.'**
  String get verificationReasonDocumentUnreadable;

  /// No description provided for @verificationReasonDocumentSuspicious.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التأكد من أصالة المستند.'**
  String get verificationReasonDocumentSuspicious;

  /// No description provided for @verificationReasonDocumentExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية المستند المقدم.'**
  String get verificationReasonDocumentExpired;

  /// No description provided for @verificationReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من المستندات المقدمة.'**
  String get verificationReasonOther;

  /// No description provided for @verificationReasonFallback.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التحقق من المستندات المقدمة. راجع بياناتك وحاول مرة أخرى.'**
  String get verificationReasonFallback;

  /// No description provided for @verificationOutcomeNextTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما الخطوة التالية'**
  String get verificationOutcomeNextTitle;

  /// No description provided for @verificationOutcomeNextBody.
  ///
  /// In ar, this message translates to:
  /// **'راجع بياناتك والتقط صورًا جديدة وواضحة ثم أرسل طلب التوثيق مرة أخرى.'**
  String get verificationOutcomeNextBody;

  /// No description provided for @homePersonalVerificationLabel.
  ///
  /// In ar, this message translates to:
  /// **'توثيق الحساب الشخصي'**
  String get homePersonalVerificationLabel;

  /// No description provided for @homeMyPharmaciesTitle.
  ///
  /// In ar, this message translates to:
  /// **'صيدلياتي'**
  String get homeMyPharmaciesTitle;

  /// No description provided for @homeMyPharmaciesSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة كل صيدلية وحالة توثيقها'**
  String get homeMyPharmaciesSubtitle;

  /// No description provided for @pharmaciesTitle.
  ///
  /// In ar, this message translates to:
  /// **'صيدلياتي'**
  String get pharmaciesTitle;

  /// No description provided for @pharmacyAddAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صيدلية'**
  String get pharmacyAddAction;

  /// No description provided for @pharmacyEditAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصيدلية'**
  String get pharmacyEditAction;

  /// No description provided for @pharmacyEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صيدليات بعد'**
  String get pharmacyEmptyTitle;

  /// No description provided for @pharmacyEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف صيدليتك الأولى لإدارة بياناتها وتوثيقها.'**
  String get pharmacyEmptyBody;

  /// No description provided for @pharmacyLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الصيدليات'**
  String get pharmacyLoadErrorTitle;

  /// No description provided for @pharmacyLoadErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'حاول مرة أخرى لتحميل صيدلياتك.'**
  String get pharmacyLoadErrorBody;

  /// No description provided for @pharmacyOfflineTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت'**
  String get pharmacyOfflineTitle;

  /// No description provided for @pharmacyOfflineBody.
  ///
  /// In ar, this message translates to:
  /// **'أعد الاتصال بالإنترنت ثم حاول مرة أخرى.'**
  String get pharmacyOfflineBody;

  /// No description provided for @pharmacyLimitReached.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأقصى وهو 10 صيدليات لهذا الحساب.'**
  String get pharmacyLimitReached;

  /// No description provided for @pharmacyStatusUnverified.
  ///
  /// In ar, this message translates to:
  /// **'غير موثقة'**
  String get pharmacyStatusUnverified;

  /// No description provided for @pharmacyStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get pharmacyStatusPending;

  /// No description provided for @pharmacyStatusVerified.
  ///
  /// In ar, this message translates to:
  /// **'موثقة'**
  String get pharmacyStatusVerified;

  /// No description provided for @pharmacyStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'غير معتمدة'**
  String get pharmacyStatusRejected;

  /// No description provided for @pharmacyStatusSemantics.
  ///
  /// In ar, this message translates to:
  /// **'حالة توثيق الصيدلية: {status}'**
  String pharmacyStatusSemantics(String status);

  /// No description provided for @pharmacyAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة صيدلية'**
  String get pharmacyAddTitle;

  /// No description provided for @pharmacyEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الصيدلية'**
  String get pharmacyEditTitle;

  /// No description provided for @pharmacyLicenseHolderLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل لصاحب الترخيص'**
  String get pharmacyLicenseHolderLabel;

  /// No description provided for @pharmacyManagerLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل للمدير'**
  String get pharmacyManagerLabel;

  /// No description provided for @pharmacyLicenseNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الترخيص'**
  String get pharmacyLicenseNumberLabel;

  /// No description provided for @pharmacyGovernorateLabel.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة'**
  String get pharmacyGovernorateLabel;

  /// No description provided for @pharmacyGovernorateHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر المحافظة'**
  String get pharmacyGovernorateHint;

  /// No description provided for @pharmacyAddressLabel.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالتفصيل'**
  String get pharmacyAddressLabel;

  /// No description provided for @pharmacyAddressHint.
  ///
  /// In ar, this message translates to:
  /// **'الشارع والعقار والمنطقة وأقرب علامة مميزة'**
  String get pharmacyAddressHint;

  /// No description provided for @pharmacySaveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الصيدلية'**
  String get pharmacySaveAction;

  /// No description provided for @pharmacyAddedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الصيدلية بنجاح.'**
  String get pharmacyAddedSuccess;

  /// No description provided for @pharmacyUpdatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث بيانات الصيدلية بنجاح.'**
  String get pharmacyUpdatedSuccess;

  /// No description provided for @pharmacyLockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات مقفلة'**
  String get pharmacyLockedTitle;

  /// No description provided for @pharmacyLockedPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعديل البيانات أثناء مراجعة طلب التوثيق.'**
  String get pharmacyLockedPendingBody;

  /// No description provided for @pharmacyLockedVerifiedBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعديل بيانات صيدلية موثقة.'**
  String get pharmacyLockedVerifiedBody;

  /// No description provided for @pharmacyDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الصيدلية'**
  String get pharmacyDetailsTitle;

  /// No description provided for @pharmacyInformationTitle.
  ///
  /// In ar, this message translates to:
  /// **'البيانات المسجلة'**
  String get pharmacyInformationTitle;

  /// No description provided for @pharmacyVerificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق الصيدلية'**
  String get pharmacyVerificationTitle;

  /// No description provided for @pharmacyVerifyAction.
  ///
  /// In ar, this message translates to:
  /// **'توثيق هذه الصيدلية'**
  String get pharmacyVerifyAction;

  /// No description provided for @pharmacyContinueVerificationAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التوثيق'**
  String get pharmacyContinueVerificationAction;

  /// No description provided for @pharmacyStartAgainAction.
  ///
  /// In ar, this message translates to:
  /// **'البدء من جديد'**
  String get pharmacyStartAgainAction;

  /// No description provided for @pharmacyVerifiedBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد هوية هذه الصيدلية.'**
  String get pharmacyVerifiedBody;

  /// No description provided for @pharmacyPendingBody.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال المستندات وهي قيد المراجعة.'**
  String get pharmacyPendingBody;

  /// No description provided for @pharmacyRejectedBody.
  ///
  /// In ar, this message translates to:
  /// **'تعذر اعتماد طلب التوثيق السابق.'**
  String get pharmacyRejectedBody;

  /// No description provided for @pharmacyUnverifiedBody.
  ///
  /// In ar, this message translates to:
  /// **'وثق هذه الصيدلية قبل استخدام مزايا المالك الموثق.'**
  String get pharmacyUnverifiedBody;

  /// No description provided for @pharmacyVerificationIntroTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق هذه الصيدلية'**
  String get pharmacyVerificationIntroTitle;

  /// No description provided for @pharmacyVerificationIntroBody.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إلى مستند الهوية وترخيص الصيدلية وصورة الواجهة لتأكيد المنشأة.'**
  String get pharmacyVerificationIntroBody;

  /// No description provided for @pharmacyVerificationDuration.
  ///
  /// In ar, this message translates to:
  /// **'تبدأ المراجعة بعد الإرسال. يمكنك العودة هنا لمعرفة الحالة.'**
  String get pharmacyVerificationDuration;

  /// No description provided for @pharmacyVerificationFourPhotos.
  ///
  /// In ar, this message translates to:
  /// **'يقدم صاحب الترخيص أو المدير أربع صور.'**
  String get pharmacyVerificationFourPhotos;

  /// No description provided for @pharmacyVerificationFivePhotos.
  ///
  /// In ar, this message translates to:
  /// **'يقدم المستأجر أو الشريك أيضًا مستند تفويض رسمي.'**
  String get pharmacyVerificationFivePhotos;

  /// No description provided for @pharmacyVerificationConsent.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على جمع هذه المستندات ومراجعتها لتوثيق الصيدلية.'**
  String get pharmacyVerificationConsent;

  /// No description provided for @pharmacyVerificationStepIntro.
  ///
  /// In ar, this message translates to:
  /// **'المتطلبات'**
  String get pharmacyVerificationStepIntro;

  /// No description provided for @pharmacyVerificationStepDetails.
  ///
  /// In ar, this message translates to:
  /// **'بيانات مقدم الطلب'**
  String get pharmacyVerificationStepDetails;

  /// No description provided for @pharmacyVerificationStepCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الأمان'**
  String get pharmacyVerificationStepCode;

  /// No description provided for @pharmacyVerificationStepPhotos.
  ///
  /// In ar, this message translates to:
  /// **'الصور والإرسال'**
  String get pharmacyVerificationStepPhotos;

  /// No description provided for @pharmacyApplicantRelationLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفتك في الصيدلية'**
  String get pharmacyApplicantRelationLabel;

  /// No description provided for @pharmacyRelationLicenseHolder.
  ///
  /// In ar, this message translates to:
  /// **'صاحب الترخيص'**
  String get pharmacyRelationLicenseHolder;

  /// No description provided for @pharmacyRelationLicenseHolderBody.
  ///
  /// In ar, this message translates to:
  /// **'الشخص المسجل كصاحب الترخيص في ترخيص الصيدلية.'**
  String get pharmacyRelationLicenseHolderBody;

  /// No description provided for @pharmacyRelationManager.
  ///
  /// In ar, this message translates to:
  /// **'المدير'**
  String get pharmacyRelationManager;

  /// No description provided for @pharmacyRelationManagerBody.
  ///
  /// In ar, this message translates to:
  /// **'المدير المسجل في بيانات الصيدلية الرسمية.'**
  String get pharmacyRelationManagerBody;

  /// No description provided for @pharmacyRelationLesseePartner.
  ///
  /// In ar, this message translates to:
  /// **'مستأجر أو شريك'**
  String get pharmacyRelationLesseePartner;

  /// No description provided for @pharmacyRelationLesseePartnerBody.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب عقد إيجار أو إدارة أو مستند تفويض رسمي.'**
  String get pharmacyRelationLesseePartnerBody;

  /// No description provided for @pharmacyApplicantIdTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'مستند الهوية'**
  String get pharmacyApplicantIdTypeLabel;

  /// No description provided for @pharmacyIdTypeSyndicateCard.
  ///
  /// In ar, this message translates to:
  /// **'كارنيه النقابة'**
  String get pharmacyIdTypeSyndicateCard;

  /// No description provided for @pharmacyIdTypeNationalId.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة الرقم القومي'**
  String get pharmacyIdTypeNationalId;

  /// No description provided for @pharmacyApplicantNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل لمقدم الطلب'**
  String get pharmacyApplicantNameLabel;

  /// No description provided for @pharmacyApplicantNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الاسم كما يظهر تمامًا في مستند الهوية'**
  String get pharmacyApplicantNameHint;

  /// No description provided for @pharmacyApplicantNameHelper.
  ///
  /// In ar, this message translates to:
  /// **'الاسم المقترح قابل للتعديل ويجب أن يطابق الهوية تمامًا.'**
  String get pharmacyApplicantNameHelper;

  /// No description provided for @pharmacyChallengeInstruction.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هذا الكود بخط اليد على ورقة وضعه بوضوح أمام الصيدلية في صورة الواجهة.'**
  String get pharmacyChallengeInstruction;

  /// No description provided for @pharmacyNewCodeAction.
  ///
  /// In ar, this message translates to:
  /// **'الحصول على كود جديد'**
  String get pharmacyNewCodeAction;

  /// No description provided for @pharmacyRenewTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصور القديمة؟'**
  String get pharmacyRenewTitle;

  /// No description provided for @pharmacyRenewBody.
  ///
  /// In ar, this message translates to:
  /// **'ينشئ الكود الجديد مجموعة رفع جديدة. سيتم تجاهل كل صور المجموعة القديمة ويجب التقاطها مرة أخرى.'**
  String get pharmacyRenewBody;

  /// No description provided for @pharmacyRenewConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف الصور والحصول على كود جديد'**
  String get pharmacyRenewConfirm;

  /// No description provided for @pharmacySlotIdFront.
  ///
  /// In ar, this message translates to:
  /// **'وجه مستند الهوية'**
  String get pharmacySlotIdFront;

  /// No description provided for @pharmacySlotIdFrontBody.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة للوجه الأمامي من مستند الهوية المحدد.'**
  String get pharmacySlotIdFrontBody;

  /// No description provided for @pharmacySlotIdBack.
  ///
  /// In ar, this message translates to:
  /// **'ظهر مستند الهوية'**
  String get pharmacySlotIdBack;

  /// No description provided for @pharmacySlotIdBackBody.
  ///
  /// In ar, this message translates to:
  /// **'صورة واضحة للوجه الخلفي من مستند الهوية المحدد.'**
  String get pharmacySlotIdBackBody;

  /// No description provided for @pharmacySlotLicense.
  ///
  /// In ar, this message translates to:
  /// **'ترخيص الصيدلية'**
  String get pharmacySlotLicense;

  /// No description provided for @pharmacySlotLicenseBody.
  ///
  /// In ar, this message translates to:
  /// **'صورة كاملة وواضحة لترخيص الصيدلية الحالي.'**
  String get pharmacySlotLicenseBody;

  /// No description provided for @pharmacySlotFacade.
  ///
  /// In ar, this message translates to:
  /// **'واجهة الصيدلية مع الكود'**
  String get pharmacySlotFacade;

  /// No description provided for @pharmacySlotFacadeBody.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الواجهة وكود الأمان المكتوب بوضوح في صورة واحدة.'**
  String get pharmacySlotFacadeBody;

  /// No description provided for @pharmacySlotAuthorization.
  ///
  /// In ar, this message translates to:
  /// **'مستند التفويض'**
  String get pharmacySlotAuthorization;

  /// No description provided for @pharmacySlotAuthorizationBody.
  ///
  /// In ar, this message translates to:
  /// **'عقد إيجار أو إدارة أو مستند تفويض رسمي.'**
  String get pharmacySlotAuthorizationBody;

  /// No description provided for @pharmacySubmitAction.
  ///
  /// In ar, this message translates to:
  /// **'إرسال توثيق الصيدلية'**
  String get pharmacySubmitAction;

  /// No description provided for @pharmacySubmissionSuccessTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب التوثيق'**
  String get pharmacySubmissionSuccessTitle;

  /// No description provided for @pharmacySubmissionSuccessBody.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام مستنداتك. عد إلى هذه الصيدلية لمعرفة حالة المراجعة.'**
  String get pharmacySubmissionSuccessBody;

  /// No description provided for @pharmacySubmissionDoneAction.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الصيدلية'**
  String get pharmacySubmissionDoneAction;

  /// No description provided for @pharmacyMissingFilesRenew.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تأكيد بعض الملفات المرفوعة. احصل على كود جديد والتقط كل الصور مرة أخرى.'**
  String get pharmacyMissingFilesRenew;

  /// No description provided for @pharmacyTooManyAttempts.
  ///
  /// In ar, this message translates to:
  /// **'وصل هذا الحساب إلى خمس مرات لإنشاء كود توثيق خلال 24 ساعة. الحد مشترك بين جميع الصيدليات والتوثيق الشخصي. حاول بعد إعادة ضبط مهلة الحساب.'**
  String get pharmacyTooManyAttempts;

  /// No description provided for @pharmacyReasonApplicantMismatch.
  ///
  /// In ar, this message translates to:
  /// **'هوية مقدم الطلب أو اسمه أو صفته غير مطابقة للسجلات الرسمية.'**
  String get pharmacyReasonApplicantMismatch;

  /// No description provided for @pharmacyReasonLicenseMismatch.
  ///
  /// In ar, this message translates to:
  /// **'بيانات ترخيص الصيدلية غير مطابقة للبيانات المسجلة.'**
  String get pharmacyReasonLicenseMismatch;

  /// No description provided for @pharmacyReasonFacadeMismatch.
  ///
  /// In ar, this message translates to:
  /// **'واجهة الصيدلية غير مطابقة للاسم أو العنوان المسجل.'**
  String get pharmacyReasonFacadeMismatch;

  /// No description provided for @pharmacyReasonCodeInvalid.
  ///
  /// In ar, this message translates to:
  /// **'كود الأمان المكتوب غير موجود أو غير صحيح أو غير واضح.'**
  String get pharmacyReasonCodeInvalid;

  /// No description provided for @pharmacyReasonDocumentUnreadable.
  ///
  /// In ar, this message translates to:
  /// **'أحد المستندات غير واضح بما يكفي للمراجعة.'**
  String get pharmacyReasonDocumentUnreadable;

  /// No description provided for @pharmacyReasonDocumentSuspicious.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التأكد من أصالة أحد المستندات.'**
  String get pharmacyReasonDocumentSuspicious;

  /// No description provided for @pharmacyReasonAuthorizationMissing.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم تقديم عقد أو تفويض رسمي صالح.'**
  String get pharmacyReasonAuthorizationMissing;

  /// No description provided for @pharmacyReasonOther.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال توثيق الصيدلية.'**
  String get pharmacyReasonOther;

  /// No description provided for @pharmacyReasonFallback.
  ///
  /// In ar, this message translates to:
  /// **'تعذر توثيق الصيدلية. راجع البيانات وحاول مرة أخرى.'**
  String get pharmacyReasonFallback;

  /// No description provided for @pharmacyErrorUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك. سجل الدخول وحاول مرة أخرى.'**
  String get pharmacyErrorUnauthorized;

  /// No description provided for @pharmacyErrorProfileMissing.
  ///
  /// In ar, this message translates to:
  /// **'ملف حسابك غير مكتمل.'**
  String get pharmacyErrorProfileMissing;

  /// No description provided for @pharmacyErrorWrongRole.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب هذا الإجراء دور مالك صيدلية.'**
  String get pharmacyErrorWrongRole;

  /// No description provided for @pharmacyErrorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على هذه الصيدلية.'**
  String get pharmacyErrorNotFound;

  /// No description provided for @pharmacyErrorLocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تعديل هذه الصيدلية في حالة التوثيق الحالية.'**
  String get pharmacyErrorLocked;

  /// No description provided for @pharmacyErrorTooMany.
  ///
  /// In ar, this message translates to:
  /// **'يحتوي هذا الحساب بالفعل على الحد الأقصى وهو 10 صيدليات.'**
  String get pharmacyErrorTooMany;

  /// No description provided for @pharmacyErrorDuplicate.
  ///
  /// In ar, this message translates to:
  /// **'توجد صيدلية بهذا الترخيص في المحافظة المحددة بالفعل.'**
  String get pharmacyErrorDuplicate;

  /// No description provided for @pharmacyErrorConsent.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة مطلوبة قبل بدء التوثيق.'**
  String get pharmacyErrorConsent;

  /// No description provided for @pharmacyErrorRelation.
  ///
  /// In ar, this message translates to:
  /// **'اختر صفة صحيحة في الصيدلية.'**
  String get pharmacyErrorRelation;

  /// No description provided for @pharmacyErrorIdType.
  ///
  /// In ar, this message translates to:
  /// **'اختر مستند هوية صحيحًا.'**
  String get pharmacyErrorIdType;

  /// No description provided for @pharmacyErrorName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمًا كاملًا صحيحًا من ثلاثة أجزاء على الأقل.'**
  String get pharmacyErrorName;

  /// No description provided for @pharmacyErrorLicense.
  ///
  /// In ar, this message translates to:
  /// **'استخدم الحروف والأرقام و / أو - فقط في رقم الترخيص.'**
  String get pharmacyErrorLicense;

  /// No description provided for @pharmacyErrorAddress.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوانًا تفصيليًا بين 10 و300 حرف.'**
  String get pharmacyErrorAddress;

  /// No description provided for @pharmacyErrorReference.
  ///
  /// In ar, this message translates to:
  /// **'المحافظة المحددة لم تعد متاحة.'**
  String get pharmacyErrorReference;

  /// No description provided for @pharmacyErrorPending.
  ///
  /// In ar, this message translates to:
  /// **'يوجد طلب توثيق قيد المراجعة بالفعل.'**
  String get pharmacyErrorPending;

  /// No description provided for @pharmacyErrorVerified.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصيدلية موثقة بالفعل.'**
  String get pharmacyErrorVerified;

  /// No description provided for @pharmacyErrorRequestNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على طلب التوثيق.'**
  String get pharmacyErrorRequestNotFound;

  /// No description provided for @pharmacyErrorInvalidState.
  ///
  /// In ar, this message translates to:
  /// **'تغيرت حالة التوثيق. حدث الصفحة وحاول مرة أخرى.'**
  String get pharmacyErrorInvalidState;

  /// No description provided for @pharmacyErrorExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية كود الأمان. احصل على كود جديد للمتابعة.'**
  String get pharmacyErrorExpired;

  /// No description provided for @pharmacyErrorMissingFiles.
  ///
  /// In ar, this message translates to:
  /// **'بعض الصور المطلوبة غير موجودة.'**
  String get pharmacyErrorMissingFiles;

  /// No description provided for @pharmacyErrorOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. أعد الاتصال وحاول مرة أخرى.'**
  String get pharmacyErrorOffline;

  /// No description provided for @pharmacyErrorUnknown.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الإجراء. حاول مرة أخرى.'**
  String get pharmacyErrorUnknown;

  /// No description provided for @pharmacyLocationSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get pharmacyLocationSectionTitle;

  /// No description provided for @pharmacyLocationSet.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الموقع'**
  String get pharmacyLocationSet;

  /// No description provided for @pharmacyLocationNotSet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم حفظ موقع'**
  String get pharmacyLocationNotSet;

  /// No description provided for @pharmacyLocationLocked.
  ///
  /// In ar, this message translates to:
  /// **'دائم بعد التوثيق'**
  String get pharmacyLocationLocked;

  /// No description provided for @pharmacyLocationSetAction.
  ///
  /// In ar, this message translates to:
  /// **'تحديد موقع الصيدلية'**
  String get pharmacyLocationSetAction;

  /// No description provided for @pharmacyLocationChangeAction.
  ///
  /// In ar, this message translates to:
  /// **'تحديث موقع الصيدلية'**
  String get pharmacyLocationChangeAction;

  /// No description provided for @pharmacyLocationTitle.
  ///
  /// In ar, this message translates to:
  /// **'موقع الصيدلية'**
  String get pharmacyLocationTitle;

  /// No description provided for @pharmacyLocationRationaleTitle.
  ///
  /// In ar, this message translates to:
  /// **'استخدام موقعك الحالي'**
  String get pharmacyLocationRationaleTitle;

  /// No description provided for @pharmacyLocationRationaleBody.
  ///
  /// In ar, this message translates to:
  /// **'نستخدم موقعك مرة واحدة لحساب مسافات تقريبية للباحثين عن عمل. لا نعرض لهم الإحداثيات الدقيقة.'**
  String get pharmacyLocationRationaleBody;

  /// No description provided for @pharmacyLocationUnverifiedWarning.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغيير هذا الموقع حتى يتم توثيق الصيدلية.'**
  String get pharmacyLocationUnverifiedWarning;

  /// No description provided for @pharmacyLocationVerifiedWarning.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصيدلية موثقة بالفعل. بعد الحفظ يصبح الموقع دائمًا للمالك ولا يمكن تغييره.'**
  String get pharmacyLocationVerifiedWarning;

  /// No description provided for @pharmacyLocationContinueAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get pharmacyLocationContinueAction;

  /// No description provided for @pharmacyLocationLocatingTitle.
  ///
  /// In ar, this message translates to:
  /// **'جار تحديد موقعك'**
  String get pharmacyLocationLocatingTitle;

  /// No description provided for @pharmacyLocationLocatingBody.
  ///
  /// In ar, this message translates to:
  /// **'قف عند الصيدلية واترك خدمة الموقع مفعلة حتى نحصل على قراءة دقيقة.'**
  String get pharmacyLocationLocatingBody;

  /// No description provided for @pharmacyLocationServicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع متوقفة'**
  String get pharmacyLocationServicesTitle;

  /// No description provided for @pharmacyLocationServicesBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل خدمة الموقع في الجهاز، ثم ارجع وحاول مرة أخرى.'**
  String get pharmacyLocationServicesBody;

  /// No description provided for @pharmacyLocationOpenSettingsAction.
  ///
  /// In ar, this message translates to:
  /// **'فتح إعدادات الموقع'**
  String get pharmacyLocationOpenSettingsAction;

  /// No description provided for @pharmacyLocationPermissionTitle.
  ///
  /// In ar, this message translates to:
  /// **'إذن الموقع مطلوب'**
  String get pharmacyLocationPermissionTitle;

  /// No description provided for @pharmacyLocationPermissionBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالوصول إلى الموقع أثناء استخدام التطبيق، ثم حاول مرة أخرى.'**
  String get pharmacyLocationPermissionBody;

  /// No description provided for @pharmacyLocationPermissionPermanentBody.
  ///
  /// In ar, this message translates to:
  /// **'الوصول إلى الموقع محظور لتطبيق ميد أركان. افتح إعدادات التطبيق واسمح به أثناء الاستخدام.'**
  String get pharmacyLocationPermissionPermanentBody;

  /// No description provided for @pharmacyLocationOpenAppSettingsAction.
  ///
  /// In ar, this message translates to:
  /// **'فتح إعدادات التطبيق'**
  String get pharmacyLocationOpenAppSettingsAction;

  /// No description provided for @pharmacyLocationLowAccuracyTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموقع الدقيق مطلوب'**
  String get pharmacyLocationLowAccuracyTitle;

  /// No description provided for @pharmacyLocationLowAccuracyBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الموقع الدقيق لتطبيق ميد أركان من إعدادات التطبيق، وقف عند الصيدلية، ثم حاول مرة أخرى.'**
  String get pharmacyLocationLowAccuracyBody;

  /// No description provided for @pharmacyLocationTimeoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'استغرق تحديد الموقع وقتًا طويلًا'**
  String get pharmacyLocationTimeoutTitle;

  /// No description provided for @pharmacyLocationTimeoutBody.
  ///
  /// In ar, this message translates to:
  /// **'انتقل إلى مكان مفتوح قرب الصيدلية وتأكد من خدمة الموقع ثم حاول مرة أخرى.'**
  String get pharmacyLocationTimeoutBody;

  /// No description provided for @pharmacyLocationCaptureFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة الموقع'**
  String get pharmacyLocationCaptureFailedTitle;

  /// No description provided for @pharmacyLocationCaptureFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من خدمة الموقع وحاول مرة أخرى من مدخل الصيدلية.'**
  String get pharmacyLocationCaptureFailedBody;

  /// No description provided for @pharmacyLocationRetryAction.
  ///
  /// In ar, this message translates to:
  /// **'المحاولة مرة أخرى'**
  String get pharmacyLocationRetryAction;

  /// No description provided for @pharmacyLocationConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد هذا الموقع'**
  String get pharmacyLocationConfirmTitle;

  /// No description provided for @pharmacyLocationAccuracyExcellent.
  ///
  /// In ar, this message translates to:
  /// **'الدقة: جيدة جدًا'**
  String get pharmacyLocationAccuracyExcellent;

  /// No description provided for @pharmacyLocationAccuracyGood.
  ///
  /// In ar, this message translates to:
  /// **'الدقة: جيدة'**
  String get pharmacyLocationAccuracyGood;

  /// No description provided for @pharmacyLocationAccuracyAcceptable.
  ///
  /// In ar, this message translates to:
  /// **'الدقة: مقبولة'**
  String get pharmacyLocationAccuracyAcceptable;

  /// No description provided for @pharmacyLocationStandReminder.
  ///
  /// In ar, this message translates to:
  /// **'تأكد أنك تقف عند الصيدلية قبل الحفظ.'**
  String get pharmacyLocationStandReminder;

  /// No description provided for @pharmacyLocationSaveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الموقع'**
  String get pharmacyLocationSaveAction;

  /// No description provided for @pharmacyLocationSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ موقع الصيدلية.'**
  String get pharmacyLocationSuccess;

  /// No description provided for @pharmacyLocationLockedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الموقع مقفل'**
  String get pharmacyLocationLockedTitle;

  /// No description provided for @pharmacyLocationLockedBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصيدلية الموثقة لها موقع محفوظ بالفعل ولا يستطيع المالك تغييره.'**
  String get pharmacyLocationLockedBody;

  /// No description provided for @pharmacyLocationLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح إعداد الموقع'**
  String get pharmacyLocationLoadErrorTitle;

  /// No description provided for @pharmacyLocationSaveErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم حفظ الموقع'**
  String get pharmacyLocationSaveErrorTitle;

  /// No description provided for @pharmacyLocationSaveErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'حدد الموقع مرة أخرى ثم أعد المحاولة.'**
  String get pharmacyLocationSaveErrorBody;

  /// No description provided for @pharmacyLocationInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الموقع خارج النطاق المدعوم. قف عند الصيدلية وحاول مرة أخرى.'**
  String get pharmacyLocationInvalid;

  /// No description provided for @homeMyJobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'وظائفي'**
  String get homeMyJobsTitle;

  /// No description provided for @homeMyJobsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'انشر الوظائف وأدر ظهورها للباحثين عن عمل.'**
  String get homeMyJobsSubtitle;

  /// No description provided for @pharmacyJobsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوظائف'**
  String get pharmacyJobsSectionTitle;

  /// No description provided for @pharmacyPostJobAction.
  ///
  /// In ar, this message translates to:
  /// **'نشر وظيفة'**
  String get pharmacyPostJobAction;

  /// No description provided for @pharmacyViewJobsAction.
  ///
  /// In ar, this message translates to:
  /// **'عرض الوظائف'**
  String get pharmacyViewJobsAction;

  /// No description provided for @jobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'وظائفي'**
  String get jobsTitle;

  /// No description provided for @jobsPostAction.
  ///
  /// In ar, this message translates to:
  /// **'نشر وظيفة'**
  String get jobsPostAction;

  /// No description provided for @jobsAllFilter.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get jobsAllFilter;

  /// No description provided for @jobsOpenFilter.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get jobsOpenFilter;

  /// No description provided for @jobsClosedFilter.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get jobsClosedFilter;

  /// No description provided for @jobsExpiredFilter.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get jobsExpiredFilter;

  /// No description provided for @jobsAllPharmacies.
  ///
  /// In ar, this message translates to:
  /// **'كل الصيدليات'**
  String get jobsAllPharmacies;

  /// No description provided for @jobsStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get jobsStatusOpen;

  /// No description provided for @jobsStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get jobsStatusClosed;

  /// No description provided for @jobsStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get jobsStatusExpired;

  /// No description provided for @jobsCreatedLabel.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت في {date}'**
  String jobsCreatedLabel(String date);

  /// No description provided for @jobsExpiresLabel.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في {date}'**
  String jobsExpiresLabel(String date);

  /// No description provided for @jobsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'انشر أول وظيفة'**
  String get jobsEmptyTitle;

  /// No description provided for @jobsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أكمل هذه الخطوات حتى يرى الباحثون القريبون الوظيفة.'**
  String get jobsEmptyBody;

  /// No description provided for @jobsEmptyVerifyStep.
  ///
  /// In ar, this message translates to:
  /// **'وثّق صيدلية'**
  String get jobsEmptyVerifyStep;

  /// No description provided for @jobsEmptyLocationStep.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقعها'**
  String get jobsEmptyLocationStep;

  /// No description provided for @jobsEmptyPostStep.
  ///
  /// In ar, this message translates to:
  /// **'انشر أول وظيفة'**
  String get jobsEmptyPostStep;

  /// No description provided for @jobsLoadMoreAction.
  ///
  /// In ar, this message translates to:
  /// **'تحميل وظائف أخرى'**
  String get jobsLoadMoreAction;

  /// No description provided for @jobCreateTitle.
  ///
  /// In ar, this message translates to:
  /// **'نشر وظيفة'**
  String get jobCreateTitle;

  /// No description provided for @jobEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوظيفة'**
  String get jobEditTitle;

  /// No description provided for @jobPharmacyLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصيدلية'**
  String get jobPharmacyLabel;

  /// No description provided for @jobPharmacyHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر صيدلية'**
  String get jobPharmacyHint;

  /// No description provided for @jobPharmacyNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'يجب توثيق هذه الصيدلية قبل نشر الوظائف.'**
  String get jobPharmacyNotVerified;

  /// No description provided for @jobPharmacyNoLocation.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقع الصيدلية قبل نشر وظيفة.'**
  String get jobPharmacyNoLocation;

  /// No description provided for @jobVerifyPharmacyAction.
  ///
  /// In ar, this message translates to:
  /// **'توثيق الصيدلية'**
  String get jobVerifyPharmacyAction;

  /// No description provided for @jobSetLocationAction.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الموقع'**
  String get jobSetLocationAction;

  /// No description provided for @jobTitleLabel.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الوظيفة'**
  String get jobTitleLabel;

  /// No description provided for @jobTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: صيدلي للوردية المسائية'**
  String get jobTitleHint;

  /// No description provided for @jobDescriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get jobDescriptionLabel;

  /// No description provided for @jobDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تفاصيل تساعد المتقدم على فهم الدور'**
  String get jobDescriptionHint;

  /// No description provided for @jobDescriptionHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. إذا أضفت وصفًا فاكتب من 20 إلى 2000 حرفًا. اذكر المهام والخبرة ومواعيد العمل دون بيانات تواصل. يُسمح بحد أقصى 3 أرقام متتالية، مثل: خبرة 3 سنوات.'**
  String get jobDescriptionHelper;

  /// No description provided for @jobPublicAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة العامة'**
  String get jobPublicAreaLabel;

  /// No description provided for @jobPublicAreaHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الدقي'**
  String get jobPublicAreaHint;

  /// No description provided for @jobPublicAreaHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية. يرى الباحثون عن عمل اسم المنطقة المختصر، لذلك نوصي بإضافته. لا تكتب العنوان التفصيلي.'**
  String get jobPublicAreaHelper;

  /// No description provided for @jobTargetRoleLabel.
  ///
  /// In ar, this message translates to:
  /// **'لمن هذه الوظيفة؟'**
  String get jobTargetRoleLabel;

  /// No description provided for @jobRolePharmacist.
  ///
  /// In ar, this message translates to:
  /// **'صيدلي'**
  String get jobRolePharmacist;

  /// No description provided for @jobRoleIntern.
  ///
  /// In ar, this message translates to:
  /// **'طالب امتياز'**
  String get jobRoleIntern;

  /// No description provided for @jobRoleBoth.
  ///
  /// In ar, this message translates to:
  /// **'صيدلي أو طالب امتياز'**
  String get jobRoleBoth;

  /// No description provided for @jobEmploymentTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع الدوام'**
  String get jobEmploymentTypeLabel;

  /// No description provided for @jobEmploymentFullTime.
  ///
  /// In ar, this message translates to:
  /// **'دوام كامل'**
  String get jobEmploymentFullTime;

  /// No description provided for @jobEmploymentPartTime.
  ///
  /// In ar, this message translates to:
  /// **'دوام جزئي'**
  String get jobEmploymentPartTime;

  /// No description provided for @jobEmploymentShift.
  ///
  /// In ar, this message translates to:
  /// **'وردية'**
  String get jobEmploymentShift;

  /// No description provided for @jobSalarySectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'الراتب (اختياري)'**
  String get jobSalarySectionTitle;

  /// No description provided for @jobSalaryMinimumLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى بالجنيه'**
  String get jobSalaryMinimumLabel;

  /// No description provided for @jobSalaryAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الراتب بالجنيه'**
  String get jobSalaryAmountLabel;

  /// No description provided for @jobSalaryAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 8000'**
  String get jobSalaryAmountHint;

  /// No description provided for @jobSalaryMaximumLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى بالجنيه'**
  String get jobSalaryMaximumLabel;

  /// No description provided for @jobSalaryPeriodLabel.
  ///
  /// In ar, this message translates to:
  /// **'فترة الراتب'**
  String get jobSalaryPeriodLabel;

  /// No description provided for @jobSalaryPeriodNone.
  ///
  /// In ar, this message translates to:
  /// **'اختر فترة الراتب'**
  String get jobSalaryPeriodNone;

  /// No description provided for @jobSalaryMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهرياً'**
  String get jobSalaryMonth;

  /// No description provided for @jobSalaryShift.
  ///
  /// In ar, this message translates to:
  /// **'لكل وردية'**
  String get jobSalaryShift;

  /// No description provided for @jobHousingLabel.
  ///
  /// In ar, this message translates to:
  /// **'السكن متاح'**
  String get jobHousingLabel;

  /// No description provided for @jobTransportLabel.
  ///
  /// In ar, this message translates to:
  /// **'بدل انتقال'**
  String get jobTransportLabel;

  /// No description provided for @jobDurationLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدة الإعلان'**
  String get jobDurationLabel;

  /// No description provided for @jobDurationDays.
  ///
  /// In ar, this message translates to:
  /// **'{count} أيام'**
  String jobDurationDays(int count);

  /// No description provided for @jobCreateAction.
  ///
  /// In ar, this message translates to:
  /// **'نشر الوظيفة'**
  String get jobCreateAction;

  /// No description provided for @jobSaveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get jobSaveAction;

  /// No description provided for @jobCreatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم نشر الوظيفة.'**
  String get jobCreatedSuccess;

  /// No description provided for @jobUpdatedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الوظيفة.'**
  String get jobUpdatedSuccess;

  /// No description provided for @jobDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الوظيفة'**
  String get jobDetailsTitle;

  /// No description provided for @jobEditAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الوظيفة'**
  String get jobEditAction;

  /// No description provided for @jobCloseAction.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق الوظيفة'**
  String get jobCloseAction;

  /// No description provided for @jobReopenAction.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح الوظيفة'**
  String get jobReopenAction;

  /// No description provided for @jobCloseConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق هذه الوظيفة؟'**
  String get jobCloseConfirmTitle;

  /// No description provided for @jobCloseConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يراها الباحثون عن عمل. يمكنك إعادة فتحها لاحقاً.'**
  String get jobCloseConfirmBody;

  /// No description provided for @jobReopenTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعادة فتح الوظيفة'**
  String get jobReopenTitle;

  /// No description provided for @jobReopenBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدة بقاء الوظيفة ظاهرة.'**
  String get jobReopenBody;

  /// No description provided for @jobCancelAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get jobCancelAction;

  /// No description provided for @jobClosedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إغلاق الوظيفة.'**
  String get jobClosedSuccess;

  /// No description provided for @jobReopenedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إعادة فتح الوظيفة.'**
  String get jobReopenedSuccess;

  /// No description provided for @jobVisibilityVisible.
  ///
  /// In ar, this message translates to:
  /// **'ظاهرة للباحثين عن عمل'**
  String get jobVisibilityVisible;

  /// No description provided for @jobVisibilityExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت هذه الوظيفة ولم تعد ظاهرة للباحثين عن عمل.'**
  String get jobVisibilityExpired;

  /// No description provided for @jobVisibilityClosed.
  ///
  /// In ar, this message translates to:
  /// **'هذه الوظيفة مغلقة وغير ظاهرة للباحثين عن عمل.'**
  String get jobVisibilityClosed;

  /// No description provided for @jobVisibilityPharmacyUnverified.
  ///
  /// In ar, this message translates to:
  /// **'الوظيفة مخفية لأن الصيدلية غير موثقة.'**
  String get jobVisibilityPharmacyUnverified;

  /// No description provided for @jobVisibilityLocationMissing.
  ///
  /// In ar, this message translates to:
  /// **'الوظيفة مخفية لأن موقع الصيدلية غير محدد.'**
  String get jobVisibilityLocationMissing;

  /// No description provided for @jobBenefitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزايا'**
  String get jobBenefitsTitle;

  /// No description provided for @jobNoBenefits.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم إضافة سكن أو بدل انتقال.'**
  String get jobNoBenefits;

  /// No description provided for @jobErrorUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'انتهت جلستك. سجّل الدخول وحاول مرة أخرى.'**
  String get jobErrorUnauthorized;

  /// No description provided for @jobErrorProfileMissing.
  ///
  /// In ar, this message translates to:
  /// **'أكمل ملف حسابك أولاً.'**
  String get jobErrorProfileMissing;

  /// No description provided for @jobErrorWrongRole.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب هذا الإجراء دور مالك صيدلية.'**
  String get jobErrorWrongRole;

  /// No description provided for @jobErrorPharmacyNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على هذه الصيدلية.'**
  String get jobErrorPharmacyNotFound;

  /// No description provided for @jobErrorPharmacyNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'وثّق هذه الصيدلية قبل نشر وظيفة أو إعادة فتحها.'**
  String get jobErrorPharmacyNotVerified;

  /// No description provided for @jobErrorLocationRequired.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقع هذه الصيدلية قبل نشر وظيفة أو إعادة فتحها.'**
  String get jobErrorLocationRequired;

  /// No description provided for @jobErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنواناً من 5 إلى 100 حرف.'**
  String get jobErrorTitle;

  /// No description provided for @jobErrorDescription.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفاً من 20 إلى 2000 حرف.'**
  String get jobErrorDescription;

  /// No description provided for @jobErrorArea.
  ///
  /// In ar, this message translates to:
  /// **'اكتب منطقة عامة من حرفين إلى 80 حرفاً أو اتركها فارغة.'**
  String get jobErrorArea;

  /// No description provided for @jobErrorContact.
  ///
  /// In ar, this message translates to:
  /// **'احذف أرقام الهاتف والروابط ومعرّفات التواصل من نص الوظيفة العام.'**
  String get jobErrorContact;

  /// No description provided for @jobErrorSalary.
  ///
  /// In ar, this message translates to:
  /// **'راجع قيم الراتب واختر الفترة عند إدخال راتب.'**
  String get jobErrorSalary;

  /// No description provided for @jobErrorTargetRole.
  ///
  /// In ar, this message translates to:
  /// **'اختر الفئة المناسبة للوظيفة.'**
  String get jobErrorTargetRole;

  /// No description provided for @jobErrorEmploymentType.
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع الدوام.'**
  String get jobErrorEmploymentType;

  /// No description provided for @jobErrorDuration.
  ///
  /// In ar, this message translates to:
  /// **'اختر 7 أو 14 أو 30 يوماً.'**
  String get jobErrorDuration;

  /// No description provided for @jobErrorReference.
  ///
  /// In ar, this message translates to:
  /// **'لم تعد إحدى القيم متاحة. حدّث الصفحة وحاول مرة أخرى.'**
  String get jobErrorReference;

  /// No description provided for @jobErrorOpenLimit.
  ///
  /// In ar, this message translates to:
  /// **'لدى هذه الصيدلية 20 وظيفة نشطة. أغلق وظيفة قبل نشر أو إعادة فتح أخرى.'**
  String get jobErrorOpenLimit;

  /// No description provided for @jobErrorDailyLimit.
  ///
  /// In ar, this message translates to:
  /// **'نشرت 10 وظائف خلال آخر 24 ساعة. حاول غداً.'**
  String get jobErrorDailyLimit;

  /// No description provided for @jobErrorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على هذه الوظيفة.'**
  String get jobErrorNotFound;

  /// No description provided for @jobErrorInvalidState.
  ///
  /// In ar, this message translates to:
  /// **'تغيرت الوظيفة على الخادم. تم تحميل أحدث حالة لها.'**
  String get jobErrorInvalidState;

  /// No description provided for @jobErrorInvalidFilter.
  ///
  /// In ar, this message translates to:
  /// **'لم تعد عوامل التصفية صالحة. حدّث القائمة.'**
  String get jobErrorInvalidFilter;

  /// No description provided for @jobErrorOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. اتصل وحاول مرة أخرى.'**
  String get jobErrorOffline;

  /// No description provided for @jobErrorUnknown.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الإجراء. حاول مرة أخرى.'**
  String get jobErrorUnknown;

  /// No description provided for @homeBrowseJobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفح الوظائف'**
  String get homeBrowseJobsTitle;

  /// No description provided for @homeBrowseJobsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اعثر على وظائف صيدليات مفتوحة تناسبك.'**
  String get homeBrowseJobsSubtitle;

  /// No description provided for @seekerSearchAction.
  ///
  /// In ar, this message translates to:
  /// **'تصفح وظائف الصيدليات المتاحة بالقرب منك.'**
  String get seekerSearchAction;

  /// No description provided for @jobPublishRoleDesc.
  ///
  /// In ar, this message translates to:
  /// **'انشر شاغرا جديدا لمن يبحثون عن عمل.'**
  String get jobPublishRoleDesc;

  /// No description provided for @homeLatestJobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحدث فرص الصيدليات'**
  String get homeLatestJobsTitle;

  /// No description provided for @homeAvailableJobsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} فرصة متاحة'**
  String homeAvailableJobsCount(int count);

  /// No description provided for @homeNearbyJobsAction.
  ///
  /// In ar, this message translates to:
  /// **'الأقرب إليّ'**
  String get homeNearbyJobsAction;

  /// No description provided for @homeViewAllJobs.
  ///
  /// In ar, this message translates to:
  /// **'عرض كل الوظائف'**
  String get homeViewAllJobs;

  /// No description provided for @jobsMoreContentHint.
  ///
  /// In ar, this message translates to:
  /// **'يوجد محتوى إضافي بالأسفل'**
  String get jobsMoreContentHint;

  /// No description provided for @seekerJobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفح الوظائف'**
  String get seekerJobsTitle;

  /// No description provided for @seekerJobsFilterAction.
  ///
  /// In ar, this message translates to:
  /// **'عوامل التصفية'**
  String get seekerJobsFilterAction;

  /// No description provided for @seekerJobsFiltersTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصفية الوظائف'**
  String get seekerJobsFiltersTitle;

  /// No description provided for @seekerJobsApplyFilters.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق عوامل التصفية'**
  String get seekerJobsApplyFilters;

  /// No description provided for @seekerJobsClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح عوامل التصفية'**
  String get seekerJobsClearFilters;

  /// No description provided for @seekerJobsActiveFilters.
  ///
  /// In ar, this message translates to:
  /// **'عوامل التصفية النشطة'**
  String get seekerJobsActiveFilters;

  /// No description provided for @seekerJobsAllGovernorates.
  ///
  /// In ar, this message translates to:
  /// **'كل المحافظات'**
  String get seekerJobsAllGovernorates;

  /// No description provided for @seekerJobsAnyOption.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get seekerJobsAnyOption;

  /// No description provided for @seekerJobsYesOption.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get seekerJobsYesOption;

  /// No description provided for @seekerJobsNoOption.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get seekerJobsNoOption;

  /// No description provided for @seekerJobsBooleanFilter.
  ///
  /// In ar, this message translates to:
  /// **'{filter}: {value}'**
  String seekerJobsBooleanFilter(String filter, String value);

  /// No description provided for @seekerJobsDistanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'المسافة'**
  String get seekerJobsDistanceLabel;

  /// No description provided for @seekerJobsWithinDistance.
  ///
  /// In ar, this message translates to:
  /// **'في نطاق {distance} كم'**
  String seekerJobsWithinDistance(int distance);

  /// No description provided for @seekerJobsAboutDistance.
  ///
  /// In ar, this message translates to:
  /// **'على بُعد نحو {distance} كم'**
  String seekerJobsAboutDistance(String distance);

  /// No description provided for @seekerJobsDistanceDisclosure.
  ///
  /// In ar, this message translates to:
  /// **'المسافات تقريبية ومقربة إلى أقرب 0.5 كم.'**
  String get seekerJobsDistanceDisclosure;

  /// No description provided for @seekerJobsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وظائف مطابقة'**
  String get seekerJobsEmptyTitle;

  /// No description provided for @seekerJobsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب مسح عامل تصفية أو أكثر لعرض وظائف إضافية.'**
  String get seekerJobsEmptyBody;

  /// No description provided for @seekerJobsLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الوظائف'**
  String get seekerJobsLoadErrorTitle;

  /// No description provided for @seekerJobsRefreshError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الوظائف. ما زالت النتائج السابقة ظاهرة.'**
  String get seekerJobsRefreshError;

  /// No description provided for @seekerJobsLocationRationaleTitle.
  ///
  /// In ar, this message translates to:
  /// **'استخدام موقعك لحساب المسافة'**
  String get seekerJobsLocationRationaleTitle;

  /// No description provided for @seekerJobsLocationRationaleBody.
  ///
  /// In ar, this message translates to:
  /// **'يُستخدم موقعك فقط لحساب المسافات ولا يتم حفظه.'**
  String get seekerJobsLocationRationaleBody;

  /// No description provided for @seekerJobsLocationContinue.
  ///
  /// In ar, this message translates to:
  /// **'استخدام موقعي'**
  String get seekerJobsLocationContinue;

  /// No description provided for @seekerJobsLocationNotNow.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get seekerJobsLocationNotNow;

  /// No description provided for @seekerJobsLocationFindingTitle.
  ///
  /// In ar, this message translates to:
  /// **'جار تحديد موقعك'**
  String get seekerJobsLocationFindingTitle;

  /// No description provided for @seekerJobsLocationFindingBody.
  ///
  /// In ar, this message translates to:
  /// **'اترك خدمة الموقع مفعلة حتى نحصل على قراءة دقيقة.'**
  String get seekerJobsLocationFindingBody;

  /// No description provided for @seekerJobsLocationServicesBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل خدمة الموقع في الجهاز ثم حاول مرة أخرى. ستظل عوامل التصفية الأخرى تعمل.'**
  String get seekerJobsLocationServicesBody;

  /// No description provided for @seekerJobsLocationPermissionBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح بالموقع أثناء استخدام التطبيق للتصفية حسب المسافة. ستظل عوامل التصفية الأخرى تعمل.'**
  String get seekerJobsLocationPermissionBody;

  /// No description provided for @seekerJobsLocationPermanentBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح إعدادات التطبيق واسمح بالموقع أثناء استخدام ميد أركان، أو أكمل دون تحديد المسافة.'**
  String get seekerJobsLocationPermanentBody;

  /// No description provided for @seekerJobsLocationLowAccuracyBody.
  ///
  /// In ar, this message translates to:
  /// **'فعّل الموقع الدقيق لتطبيق ميد أركان على أندرويد ثم حاول مرة أخرى، أو أكمل دون تحديد المسافة.'**
  String get seekerJobsLocationLowAccuracyBody;

  /// No description provided for @seekerJobsLocationTimeoutBody.
  ///
  /// In ar, this message translates to:
  /// **'استغرق تحديد الموقع وقتًا طويلًا. حاول في مكان مفتوح، أو أكمل دون تحديد المسافة.'**
  String get seekerJobsLocationTimeoutBody;

  /// No description provided for @seekerJobsLocationFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'تعذرت قراءة موقعك. حاول مرة أخرى، أو أكمل دون تحديد المسافة.'**
  String get seekerJobsLocationFailedBody;

  /// No description provided for @seekerSalaryNotSpecified.
  ///
  /// In ar, this message translates to:
  /// **'الراتب غير محدد'**
  String get seekerSalaryNotSpecified;

  /// No description provided for @seekerSalaryExact.
  ///
  /// In ar, this message translates to:
  /// **'{amount} جنيه {period}'**
  String seekerSalaryExact(String amount, String period);

  /// No description provided for @seekerSalaryRange.
  ///
  /// In ar, this message translates to:
  /// **'{minimum}–{maximum} جنيه {period}'**
  String seekerSalaryRange(String minimum, String maximum, String period);

  /// No description provided for @seekerSalaryFrom.
  ///
  /// In ar, this message translates to:
  /// **'من {amount} جنيه {period}'**
  String seekerSalaryFrom(String amount, String period);

  /// No description provided for @seekerSalaryUpTo.
  ///
  /// In ar, this message translates to:
  /// **'حتى {amount} جنيه {period}'**
  String seekerSalaryUpTo(String amount, String period);

  /// No description provided for @seekerJobsPostedNow.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت الآن'**
  String get seekerJobsPostedNow;

  /// No description provided for @seekerJobsPostedMinutes.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت منذ {count, plural, =1{دقيقة واحدة} =2{دقيقتين} few{{count} دقائق} many{{count} دقيقة} other{{count} دقيقة}}'**
  String seekerJobsPostedMinutes(int count);

  /// No description provided for @seekerJobsPostedHours.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت منذ {count, plural, =1{ساعة واحدة} =2{ساعتين} few{{count} ساعات} many{{count} ساعة} other{{count} ساعة}}'**
  String seekerJobsPostedHours(int count);

  /// No description provided for @seekerJobsPostedDays.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت منذ {count, plural, =1{يوم واحد} =2{يومين} few{{count} أيام} many{{count} يومًا} other{{count} يوم}}'**
  String seekerJobsPostedDays(int count);

  /// No description provided for @seekerJobsPostedWeeks.
  ///
  /// In ar, this message translates to:
  /// **'نُشرت منذ {count, plural, =1{أسبوع واحد} =2{أسبوعين} few{{count} أسابيع} many{{count} أسبوعًا} other{{count} أسبوع}}'**
  String seekerJobsPostedWeeks(int count);

  /// No description provided for @seekerJobUnavailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذه الوظيفة لم تعد متاحة'**
  String get seekerJobUnavailableTitle;

  /// No description provided for @seekerJobUnavailableBody.
  ///
  /// In ar, this message translates to:
  /// **'ربما أُغلقت أو انتهت أو لم تعد ظاهرة في النتائج العامة.'**
  String get seekerJobUnavailableBody;

  /// No description provided for @seekerJobBackToList.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى الوظائف'**
  String get seekerJobBackToList;

  /// No description provided for @seekerJobApplySoon.
  ///
  /// In ar, this message translates to:
  /// **'سيصبح التقديم متاحًا قريبًا.'**
  String get seekerJobApplySoon;

  /// No description provided for @seekerJobLocationLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموقع'**
  String get seekerJobLocationLabel;

  /// No description provided for @seekerJobPostedLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ النشر'**
  String get seekerJobPostedLabel;

  /// No description provided for @seekerJobExpiresLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الانتهاء'**
  String get seekerJobExpiresLabel;

  /// No description provided for @seekerJobErrorInvalidLocation.
  ///
  /// In ar, this message translates to:
  /// **'موقعك خارج النطاق المدعوم. أكمل دون تحديد المسافة أو حاول مرة أخرى.'**
  String get seekerJobErrorInvalidLocation;

  /// No description provided for @seekerJobErrorLocationRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر موقعًا واسمح بالوصول إليه قبل استخدام تصفية المسافة.'**
  String get seekerJobErrorLocationRequired;

  /// No description provided for @applicationsMyTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get applicationsMyTitle;

  /// No description provided for @applicationsMySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع طلباتك والحصة المتاحة.'**
  String get applicationsMySubtitle;

  /// No description provided for @applicationsOwnerTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتقدمون'**
  String get applicationsOwnerTitle;

  /// No description provided for @applicationsApplyAction.
  ///
  /// In ar, this message translates to:
  /// **'تقديم الآن'**
  String get applicationsApplyAction;

  /// No description provided for @applicationsSubmittedAction.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب'**
  String get applicationsSubmittedAction;

  /// No description provided for @applicationsAppliedAction.
  ///
  /// In ar, this message translates to:
  /// **'تم التقديم'**
  String get applicationsAppliedAction;

  /// No description provided for @applicationsApplyTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقديم على الوظيفة'**
  String get applicationsApplyTitle;

  /// No description provided for @applicationsConsent.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على مشاركة ملفي وبيانات التواصل مع مالك هذه الصيدلية.'**
  String get applicationsConsent;

  /// No description provided for @applicationsConsentRequired.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة مطلوبة قبل التقديم.'**
  String get applicationsConsentRequired;

  /// No description provided for @applicationsPhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل'**
  String get applicationsPhoneLabel;

  /// No description provided for @applicationsCvLabel.
  ///
  /// In ar, this message translates to:
  /// **'رابط السيرة الذاتية (اختياري)'**
  String get applicationsCvLabel;

  /// No description provided for @applicationsCvDriveHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف رابط السيرة الذاتية من Google Drive مع إتاحة العرض لمن لديه الرابط.'**
  String get applicationsCvDriveHint;

  /// No description provided for @applicationsCvInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رابط ملف Google Drive صحيحًا وآمنًا.'**
  String get applicationsCvInvalid;

  /// No description provided for @applicationsCvOpen.
  ///
  /// In ar, this message translates to:
  /// **'عرض السيرة الذاتية'**
  String get applicationsCvOpen;

  /// No description provided for @applicationsCvUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح السيرة الذاتية. حاول مرة أخرى.'**
  String get applicationsCvUnavailable;

  /// No description provided for @careerTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات المهنية'**
  String get careerTitle;

  /// No description provided for @careerAdminTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الاستشارات المهنية'**
  String get careerAdminTitle;

  /// No description provided for @careerCreate.
  ///
  /// In ar, this message translates to:
  /// **'طلب استشارة مهنية'**
  String get careerCreate;

  /// No description provided for @careerEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات استشارة حتى الآن.'**
  String get careerEmpty;

  /// No description provided for @careerQuotaExhausted.
  ///
  /// In ar, this message translates to:
  /// **'انتهت حصتك من الاستشارات. اختر باقة لطلب المزيد.'**
  String get careerQuotaExhausted;

  /// No description provided for @careerRequestFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تنفيذ الطلب. حاول مرة أخرى.'**
  String get careerRequestFailed;

  /// No description provided for @careerOwnerRole.
  ///
  /// In ar, this message translates to:
  /// **'صاحب صيدلية'**
  String get careerOwnerRole;

  /// No description provided for @careerPharmacistRole.
  ///
  /// In ar, this message translates to:
  /// **'صيدلي'**
  String get careerPharmacistRole;

  /// No description provided for @careerSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم وصول الاستشارة'**
  String get careerSubmitted;

  /// No description provided for @careerReceived.
  ///
  /// In ar, this message translates to:
  /// **'تم استلامها'**
  String get careerReceived;

  /// No description provided for @careerCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تم الانتهاء'**
  String get careerCompleted;

  /// No description provided for @careerTeamMessage.
  ///
  /// In ar, this message translates to:
  /// **'رسالة من فريق استشارات ميد أركان'**
  String get careerTeamMessage;

  /// No description provided for @careerByPhone.
  ///
  /// In ar, this message translates to:
  /// **'تمت بمكالمة هاتفية'**
  String get careerByPhone;

  /// No description provided for @careerByMessage.
  ///
  /// In ar, this message translates to:
  /// **'تمت برسالة داخل التطبيق'**
  String get careerByMessage;

  /// No description provided for @careerManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الاستشارة'**
  String get careerManage;

  /// No description provided for @careerRate.
  ///
  /// In ar, this message translates to:
  /// **'تقييم الاستشارة'**
  String get careerRate;

  /// No description provided for @careerRatePrompt.
  ///
  /// In ar, this message translates to:
  /// **'اكتملت استشارتك المهنية. قيّم الخدمة الآن.'**
  String get careerRatePrompt;

  /// No description provided for @careerRated.
  ///
  /// In ar, this message translates to:
  /// **'التقييم: {stars} من 5'**
  String careerRated(int stars);

  /// No description provided for @careerRequestAs.
  ///
  /// In ar, this message translates to:
  /// **'أطلب بصفتي'**
  String get careerRequestAs;

  /// No description provided for @careerSubject.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الاستشارة'**
  String get careerSubject;

  /// No description provided for @careerDescription.
  ///
  /// In ar, this message translates to:
  /// **'وصف الطلب'**
  String get careerDescription;

  /// No description provided for @careerInvalidText.
  ///
  /// In ar, this message translates to:
  /// **'استخدم حروفًا وأرقامًا وعلامات ترقيم معتادة فقط، والتزم بالطول المحدد.'**
  String get careerInvalidText;

  /// No description provided for @careerSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get careerSend;

  /// No description provided for @careerCompletionMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة تقديم الاستشارة'**
  String get careerCompletionMethod;

  /// No description provided for @careerMarkReceived.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستلام'**
  String get careerMarkReceived;

  /// No description provided for @careerMarkCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمكتملة'**
  String get careerMarkCompleted;

  /// No description provided for @careerReviewOptional.
  ///
  /// In ar, this message translates to:
  /// **'رأيك في الخدمة (اختياري، حتى 500 حرف)'**
  String get careerReviewOptional;

  /// No description provided for @careerInvalidReview.
  ///
  /// In ar, this message translates to:
  /// **'اختر عدد النجوم واكتب رأيًا بحروف وعلامات معتادة.'**
  String get careerInvalidReview;

  /// No description provided for @passwordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة السر'**
  String get passwordHint;

  /// No description provided for @passwordCreateHint.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get passwordCreateHint;

  /// No description provided for @passwordConfirmLabel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة السر'**
  String get passwordConfirmLabel;

  /// No description provided for @passwordConfirmHint.
  ///
  /// In ar, this message translates to:
  /// **'أعد إدخال كلمة السر'**
  String get passwordConfirmHint;

  /// No description provided for @passwordShowTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة السر'**
  String get passwordShowTooltip;

  /// No description provided for @passwordHideTooltip.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة السر'**
  String get passwordHideTooltip;

  /// No description provided for @passwordRequired.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال كلمة السر'**
  String get passwordRequired;

  /// No description provided for @passwordInvalid.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر يجب أن تكون من 8 إلى 72 حرفًا بدون رموز تحكم.'**
  String get passwordInvalid;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'تأكد أن كلمتي السر متطابقتان.'**
  String get passwordMismatch;

  /// No description provided for @passwordLogin.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول بكلمة السر'**
  String get passwordLogin;

  /// No description provided for @passwordCredentialsInvalid.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف أو البريد الإلكتروني أو كلمة السر غير صحيحة.'**
  String get passwordCredentialsInvalid;

  /// No description provided for @applicationsPhoneHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختياري إذا كان رقم الهاتف مسجلًا في حسابك.'**
  String get applicationsPhoneHelper;

  /// No description provided for @applicationsConfirmAction.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get applicationsConfirmAction;

  /// No description provided for @applicationsQuotaTitle.
  ///
  /// In ar, this message translates to:
  /// **'حصة التقديم'**
  String get applicationsQuotaTitle;

  /// No description provided for @applicationsQuotaFree.
  ///
  /// In ar, this message translates to:
  /// **'المجاني: متبقي {remaining} من {limit}'**
  String applicationsQuotaFree(int remaining, int limit);

  /// No description provided for @applicationsQuotaSubscription.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراك: متبقي {remaining}'**
  String applicationsQuotaSubscription(int remaining);

  /// No description provided for @applicationsQuotaTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي المتاح: {remaining}'**
  String applicationsQuotaTotal(int remaining);

  /// No description provided for @applicationsQuotaUsed.
  ///
  /// In ar, this message translates to:
  /// **'استهلكت {used} من {limit} من الحصة المجانية'**
  String applicationsQuotaUsed(int used, int limit);

  /// No description provided for @applicationsQuotaUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر عرض تفاصيل الحصة. يمكنك إعادة المحاولة من طلباتي.'**
  String get applicationsQuotaUnavailable;

  /// No description provided for @applicationsCannotApply.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك التقديم حاليًا.'**
  String get applicationsCannotApply;

  /// No description provided for @applicationsVerificationRequiredTitle.
  ///
  /// In ar, this message translates to:
  /// **'التوثيق مطلوب للتقديم'**
  String get applicationsVerificationRequiredTitle;

  /// No description provided for @applicationsVerificationRequiredBody.
  ///
  /// In ar, this message translates to:
  /// **'لديك رصيد تقديم متاح، لكن يجب توثيق بياناتك المهنية أولًا حتى تتمكن من التقديم على الوظائف.'**
  String get applicationsVerificationRequiredBody;

  /// No description provided for @applicationsStartVerification.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التوثيق'**
  String get applicationsStartVerification;

  /// No description provided for @applicationsAllFilter.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get applicationsAllFilter;

  /// No description provided for @applicationsStatusFilter.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب'**
  String get applicationsStatusFilter;

  /// No description provided for @applicationsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get applicationsEmptyTitle;

  /// No description provided for @applicationsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات التي ترسلها.'**
  String get applicationsEmptyBody;

  /// No description provided for @applicationsOwnerEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد متقدمون بعد'**
  String get applicationsOwnerEmptyTitle;

  /// No description provided for @applicationsOwnerEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات الجديدة لهذه الوظيفة.'**
  String get applicationsOwnerEmptyBody;

  /// No description provided for @applicationsWithdrawAction.
  ///
  /// In ar, this message translates to:
  /// **'سحب الطلب'**
  String get applicationsWithdrawAction;

  /// No description provided for @applicationsWithdrawTitle.
  ///
  /// In ar, this message translates to:
  /// **'سحب الطلب؟'**
  String get applicationsWithdrawTitle;

  /// No description provided for @applicationsWithdrawBody.
  ///
  /// In ar, this message translates to:
  /// **'سيتم سحب هذا الطلب ولا يمكن استعادته.'**
  String get applicationsWithdrawBody;

  /// No description provided for @applicationsWithdrawSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب الطلب.'**
  String get applicationsWithdrawSuccess;

  /// No description provided for @applicationsStatusChangedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة الطلب.'**
  String get applicationsStatusChangedSuccess;

  /// No description provided for @applicationsViewApplicants.
  ///
  /// In ar, this message translates to:
  /// **'عرض المتقدمين'**
  String get applicationsViewApplicants;

  /// No description provided for @applicationsApplicantKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع المتقدم'**
  String get applicationsApplicantKind;

  /// No description provided for @applicationsUniversity.
  ///
  /// In ar, this message translates to:
  /// **'الجامعة'**
  String get applicationsUniversity;

  /// No description provided for @applicationsGraduationYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج'**
  String get applicationsGraduationYear;

  /// No description provided for @applicationsContactPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل'**
  String get applicationsContactPhone;

  /// No description provided for @applicationsAppliedOn.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التقديم: {date}'**
  String applicationsAppliedOn(String date);

  /// No description provided for @applicationsStatusUpdatedOn.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {date}'**
  String applicationsStatusUpdatedOn(String date);

  /// No description provided for @applicationsProgressTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسار الطلب'**
  String get applicationsProgressTitle;

  /// No description provided for @applicationsProgressSubmittedHint.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلبك إلى الصيدلية للمراجعة.'**
  String get applicationsProgressSubmittedHint;

  /// No description provided for @applicationsProgressShortlistedHint.
  ///
  /// In ar, this message translates to:
  /// **'اختارت الصيدلية طلبك ضمن القائمة المختصرة.'**
  String get applicationsProgressShortlistedHint;

  /// No description provided for @applicationsProgressHiredHint.
  ///
  /// In ar, this message translates to:
  /// **'تم قبولك لهذه الوظيفة.'**
  String get applicationsProgressHiredHint;

  /// No description provided for @applicationsProgressRejectedHint.
  ///
  /// In ar, this message translates to:
  /// **'أنهت الصيدلية مراجعة الطلب ولم يتم اختياره.'**
  String get applicationsProgressRejectedHint;

  /// No description provided for @applicationsProgressWithdrawnHint.
  ///
  /// In ar, this message translates to:
  /// **'قمت بسحب الطلب وتوقفت مراجعته.'**
  String get applicationsProgressWithdrawnHint;

  /// No description provided for @applicationsProgressReviewStep.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الصيدلية'**
  String get applicationsProgressReviewStep;

  /// No description provided for @applicationsProgressDecisionStep.
  ///
  /// In ar, this message translates to:
  /// **'القرار النهائي'**
  String get applicationsProgressDecisionStep;

  /// No description provided for @applicationsJobUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الوظيفة غير متاحة'**
  String get applicationsJobUnavailable;

  /// No description provided for @applicationsStatusSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم التقديم'**
  String get applicationsStatusSubmitted;

  /// No description provided for @applicationsStatusShortlisted.
  ///
  /// In ar, this message translates to:
  /// **'القائمة المختصرة'**
  String get applicationsStatusShortlisted;

  /// No description provided for @applicationsStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get applicationsStatusRejected;

  /// No description provided for @applicationsStatusHired.
  ///
  /// In ar, this message translates to:
  /// **'تم التعيين'**
  String get applicationsStatusHired;

  /// No description provided for @applicationsStatusWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب الطلب'**
  String get applicationsStatusWithdrawn;

  /// No description provided for @applicationsSetShortlisted.
  ///
  /// In ar, this message translates to:
  /// **'إضافة للقائمة المختصرة'**
  String get applicationsSetShortlisted;

  /// No description provided for @applicationsSetRejected.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get applicationsSetRejected;

  /// No description provided for @applicationsSetHired.
  ///
  /// In ar, this message translates to:
  /// **'تم التعيين'**
  String get applicationsSetHired;

  /// No description provided for @applicationsStatusConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تغيير حالة الطلب؟'**
  String get applicationsStatusConfirmTitle;

  /// No description provided for @applicationsStatusConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'سيظهر التغيير للمتقدم فورًا.'**
  String get applicationsStatusConfirmBody;

  /// No description provided for @applicationsErrorAlreadyApplied.
  ///
  /// In ar, this message translates to:
  /// **'سبق أن قدمت على هذه الوظيفة.'**
  String get applicationsErrorAlreadyApplied;

  /// No description provided for @applicationsErrorNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'أكمل توثيق حسابك قبل التقديم.'**
  String get applicationsErrorNotVerified;

  /// No description provided for @applicationsErrorCredentialExpired.
  ///
  /// In ar, this message translates to:
  /// **'جدد توثيقك المهني قبل التقديم.'**
  String get applicationsErrorCredentialExpired;

  /// No description provided for @applicationsErrorIneligibleRole.
  ///
  /// In ar, this message translates to:
  /// **'دورك الموثق غير مناسب لهذه الوظيفة.'**
  String get applicationsErrorIneligibleRole;

  /// No description provided for @applicationsErrorOwnJob.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك التقديم على وظيفة تملكها.'**
  String get applicationsErrorOwnJob;

  /// No description provided for @applicationsErrorDailyLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الآمن لطلبات اليوم. حاول غدًا.'**
  String get applicationsErrorDailyLimit;

  /// No description provided for @applicationsErrorQuotaExhausted.
  ///
  /// In ar, this message translates to:
  /// **'نفدت حصة التقديم المتاحة.'**
  String get applicationsErrorQuotaExhausted;

  /// No description provided for @applicationsErrorConsentRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب الموافقة على مشاركة بياناتك.'**
  String get applicationsErrorConsentRequired;

  /// No description provided for @applicationsErrorPhoneRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم تواصل للمتابعة.'**
  String get applicationsErrorPhoneRequired;

  /// No description provided for @applicationsErrorInvalidPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم تواصل مصريًا صحيحًا.'**
  String get applicationsErrorInvalidPhone;

  /// No description provided for @applicationsErrorJobUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'هذه الوظيفة لم تعد تستقبل طلبات.'**
  String get applicationsErrorJobUnavailable;

  /// No description provided for @applicationsErrorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب لم يعد متاحًا.'**
  String get applicationsErrorNotFound;

  /// No description provided for @applicationsErrorProfileMissing.
  ///
  /// In ar, this message translates to:
  /// **'أكمل ملفك الشخصي قبل إدارة الطلبات.'**
  String get applicationsErrorProfileMissing;

  /// No description provided for @applicationsErrorInvalidState.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا التغيير متاحًا. تم تحديث القائمة.'**
  String get applicationsErrorInvalidState;

  /// No description provided for @applicationsErrorForbidden.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك صلاحية إدارة هذه الطلبات.'**
  String get applicationsErrorForbidden;

  /// No description provided for @applicationsErrorGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الطلب. حاول مرة أخرى.'**
  String get applicationsErrorGeneric;

  /// No description provided for @applicationsDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل تقديمك'**
  String get applicationsDetailsTitle;

  /// No description provided for @applicationsStatusLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل حالة تقديمك. حاول مرة أخرى.'**
  String get applicationsStatusLoadError;

  /// No description provided for @savedJobsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوظائف المحفوظة'**
  String get savedJobsTitle;

  /// No description provided for @homeSectionViewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get homeSectionViewAll;

  /// No description provided for @savedJobsHomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اعرض الوظائف التي حفظتها للرجوع إليها لاحقًا.'**
  String get savedJobsHomeSubtitle;

  /// No description provided for @savedJobsSaveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الوظيفة'**
  String get savedJobsSaveAction;

  /// No description provided for @savedJobsRemoveAction.
  ///
  /// In ar, this message translates to:
  /// **'إزالة الوظيفة من المحفوظات'**
  String get savedJobsRemoveAction;

  /// No description provided for @savedJobsSavedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الوظيفة.'**
  String get savedJobsSavedSuccess;

  /// No description provided for @savedJobsRemovedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إزالة الوظيفة من المحفوظات.'**
  String get savedJobsRemovedSuccess;

  /// No description provided for @savedJobsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد وظائف محفوظة'**
  String get savedJobsEmptyTitle;

  /// No description provided for @savedJobsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الوظائف التي تحفظها.'**
  String get savedJobsEmptyBody;

  /// No description provided for @savedJobsErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوظائف المحفوظة غير متاحة'**
  String get savedJobsErrorTitle;

  /// No description provided for @savedJobsError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الوظائف المحفوظة. حاول مرة أخرى.'**
  String get savedJobsError;

  /// No description provided for @cancelButton.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancelButton;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الكل كمقروء'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات بعد'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا تحديثات الحساب وطلبات التقديم.'**
  String get notificationsEmptyBody;

  /// No description provided for @notificationsErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات غير متاحة'**
  String get notificationsErrorTitle;

  /// No description provided for @notificationsErrorBody.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الإشعارات. حاول مرة أخرى.'**
  String get notificationsErrorBody;

  /// No description provided for @notificationsOfflineTitle.
  ///
  /// In ar, this message translates to:
  /// **'أنت غير متصل بالإنترنت'**
  String get notificationsOfflineTitle;

  /// No description provided for @notificationsOfflineBody.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالإنترنت ثم حاول مرة أخرى.'**
  String get notificationsOfflineBody;

  /// No description provided for @notificationPreferencesTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفضيلات الإشعارات'**
  String get notificationPreferencesTitle;

  /// No description provided for @notificationPreferencesDescription.
  ///
  /// In ar, this message translates to:
  /// **'اختر التنبيهات التي تريد استقبالها. سيظل صندوق الوارد متاحًا.'**
  String get notificationPreferencesDescription;

  /// No description provided for @notificationPushMaster.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات الفورية'**
  String get notificationPushMaster;

  /// No description provided for @notificationPushMasterDescription.
  ///
  /// In ar, this message translates to:
  /// **'السماح بظهور التنبيهات على هذا الجهاز.'**
  String get notificationPushMasterDescription;

  /// No description provided for @notificationCategoryNewApplications.
  ///
  /// In ar, this message translates to:
  /// **'طلبات التقديم الجديدة'**
  String get notificationCategoryNewApplications;

  /// No description provided for @notificationCategoryApplicationStatus.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات حالة التقديم'**
  String get notificationCategoryApplicationStatus;

  /// No description provided for @notificationCategoryVerification.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات التوثيق'**
  String get notificationCategoryVerification;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات معطلة في إعدادات أندرويد.'**
  String get notificationPermissionDenied;

  /// No description provided for @notificationOpenSettings.
  ///
  /// In ar, this message translates to:
  /// **'فتح الإعدادات'**
  String get notificationOpenSettings;

  /// No description provided for @notificationPermissionDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تفعيل الإشعارات؟'**
  String get notificationPermissionDialogTitle;

  /// No description provided for @notificationPermissionDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكن لميد أركان تنبيهك بتحديثات التقديم وقرارات التوثيق. يمكنك تغيير ذلك لاحقًا.'**
  String get notificationPermissionDialogBody;

  /// No description provided for @notificationPermissionContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get notificationPermissionContinue;

  /// No description provided for @notificationNewApplicationTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب تقديم جديد'**
  String get notificationNewApplicationTitle;

  /// No description provided for @notificationNewApplicationBody.
  ///
  /// In ar, this message translates to:
  /// **'وصل طلب جديد على إحدى وظائفك.'**
  String get notificationNewApplicationBody;

  /// No description provided for @notificationApplicationStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث طلب التقديم'**
  String get notificationApplicationStatusTitle;

  /// No description provided for @notificationApplicationStatusBody.
  ///
  /// In ar, this message translates to:
  /// **'تغيرت حالة أحد طلبات تقديمك.'**
  String get notificationApplicationStatusBody;

  /// No description provided for @notificationPractitionerVerificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث توثيق الحساب'**
  String get notificationPractitionerVerificationTitle;

  /// No description provided for @notificationPractitionerVerificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث طلب توثيق حسابك.'**
  String get notificationPractitionerVerificationBody;

  /// No description provided for @notificationPharmacyVerificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث توثيق الصيدلية'**
  String get notificationPharmacyVerificationTitle;

  /// No description provided for @notificationPharmacyVerificationBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث طلب توثيق صيدليتك.'**
  String get notificationPharmacyVerificationBody;

  /// No description provided for @notificationGenericBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح صندوق الوارد لعرض هذا التحديث.'**
  String get notificationGenericBody;

  /// No description provided for @notificationJobChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات الوظائف'**
  String get notificationJobChannelName;

  /// No description provided for @notificationJobChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'طلبات التقديم الجديدة على وظائف الصيدلية.'**
  String get notificationJobChannelDescription;

  /// No description provided for @notificationAccountChannelName.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات الحساب'**
  String get notificationAccountChannelName;

  /// No description provided for @notificationAccountChannelDescription.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات حالات التقديم والتوثيق.'**
  String get notificationAccountChannelDescription;

  /// No description provided for @urgentTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات التغطية العاجلة'**
  String get urgentTitle;

  /// No description provided for @urgentHeaderSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استجابة فورية وتواصل مباشر مع المالك بدون انتظار'**
  String get urgentHeaderSubtitle;

  /// No description provided for @urgentAcceptImmediate.
  ///
  /// In ar, this message translates to:
  /// **'قبول الطلب فوراً'**
  String get urgentAcceptImmediate;

  /// No description provided for @urgentTodayCoverage.
  ///
  /// In ar, this message translates to:
  /// **'استلام فوري اليوم'**
  String get urgentTodayCoverage;

  /// No description provided for @urgentFeeForShift.
  ///
  /// In ar, this message translates to:
  /// **'المقابل الفوري للوردية'**
  String get urgentFeeForShift;

  /// No description provided for @urgentPerShift.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م / الوردية'**
  String urgentPerShift(String amount);

  /// No description provided for @urgentInstantPayout.
  ///
  /// In ar, this message translates to:
  /// **'سداد فوري'**
  String get urgentInstantPayout;

  /// No description provided for @urgentVerifiedInspection.
  ///
  /// In ar, this message translates to:
  /// **'تغطية تفتيش معتمدة'**
  String get urgentVerifiedInspection;

  /// No description provided for @urgentViewDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل'**
  String get urgentViewDetails;

  /// No description provided for @urgentNearYou.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلبات نشطة بالقرب منك'**
  String urgentNearYou(int count);

  /// No description provided for @urgentSubtitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب صيدلي مسؤول فوراً لتغطية تفتيش معتمد'**
  String get urgentSubtitleHint;

  /// No description provided for @urgentStartAtTime.
  ///
  /// In ar, this message translates to:
  /// **'موعد الوردية: {time}'**
  String urgentStartAtTime(String time);

  /// No description provided for @urgentOwnerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء طلب اليوم الواحد'**
  String get urgentOwnerTitle;

  /// No description provided for @urgentOwnerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اطلب صيدليًا موثقًا لتغطية يوم محدد.'**
  String get urgentOwnerSubtitle;

  /// No description provided for @urgentLiveLabel.
  ///
  /// In ar, this message translates to:
  /// **'مباشر الآن'**
  String get urgentLiveLabel;

  /// No description provided for @urgentSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get urgentSeeAll;

  /// No description provided for @urgentAvailableAction.
  ///
  /// In ar, this message translates to:
  /// **'أنا جاهز'**
  String get urgentAvailableAction;

  /// No description provided for @urgentResponded.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرد'**
  String get urgentResponded;

  /// No description provided for @urgentFee.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ج.م لليوم'**
  String urgentFee(String amount);

  /// No description provided for @urgentDuration.
  ///
  /// In ar, this message translates to:
  /// **'{hours} ساعات'**
  String urgentDuration(int hours);

  /// No description provided for @urgentShiftDurationValue.
  ///
  /// In ar, this message translates to:
  /// **'مدة الوردية: {hours} ساعات'**
  String urgentShiftDurationValue(int hours);

  /// No description provided for @urgentDistance.
  ///
  /// In ar, this message translates to:
  /// **'حوالي {distance} كم'**
  String urgentDistance(String distance);

  /// No description provided for @urgentEta.
  ///
  /// In ar, this message translates to:
  /// **'وقت الوصول المتوقع'**
  String get urgentEta;

  /// No description provided for @urgentEtaMinutes.
  ///
  /// In ar, this message translates to:
  /// **'خلال {minutes} دقيقة'**
  String urgentEtaMinutes(int minutes);

  /// No description provided for @urgentConsent.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على مشاركة اسمي وسنة التخرج ورقم التواصل مع الصيدلية.'**
  String get urgentConsent;

  /// No description provided for @urgentOwnerChooses.
  ///
  /// In ar, this message translates to:
  /// **'يراجع صاحب الصيدلية الردود ويختار صيدليًا واحدًا.'**
  String get urgentOwnerChooses;

  /// No description provided for @urgentEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات مباشرة'**
  String get urgentEmptyTitle;

  /// No description provided for @urgentEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات الجديدة داخل محافظتك.'**
  String get urgentEmptyBody;

  /// No description provided for @urgentLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات العاجلة. حاول مرة أخرى.'**
  String get urgentLoadError;

  /// No description provided for @urgentResponseSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال ردك إلى الصيدلية.'**
  String get urgentResponseSuccess;

  /// No description provided for @urgentOverviewBroadcast.
  ///
  /// In ar, this message translates to:
  /// **'يُرسل فورًا إلى الصيادلة الموثقين المؤهلين في المحافظة نفسها.'**
  String get urgentOverviewBroadcast;

  /// No description provided for @urgentOverviewWindow.
  ///
  /// In ar, this message translates to:
  /// **'يظل الطلب مباشرًا حتى 24 ساعة أو حتى وقت بدايته.'**
  String get urgentOverviewWindow;

  /// No description provided for @urgentOverviewChoice.
  ///
  /// In ar, this message translates to:
  /// **'تختار أحد المستجيبين ثم تتبادلان بيانات التواصل مباشرة.'**
  String get urgentOverviewChoice;

  /// No description provided for @urgentOverviewRefund.
  ///
  /// In ar, this message translates to:
  /// **'إذا لم يرد أحد، يعود الرصيد المجاني أو يصبح المبلغ مستحق الاسترداد.'**
  String get urgentOverviewRefund;

  /// No description provided for @urgentEligibleCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} صيدليًا مؤهلًا'**
  String urgentEligibleCount(int count);

  /// No description provided for @urgentPlan.
  ///
  /// In ar, this message translates to:
  /// **'الباقة الحالية: {name}'**
  String urgentPlan(String name);

  /// No description provided for @urgentIncludedRemaining.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المجانية المتبقية: {count}'**
  String urgentIncludedRemaining(int count);

  /// No description provided for @urgentNoSubscription.
  ///
  /// In ar, this message translates to:
  /// **'لا يحتاج اشتراكًا'**
  String get urgentNoSubscription;

  /// No description provided for @urgentCreateRequest.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء طلب عاجل'**
  String get urgentCreateRequest;

  /// No description provided for @urgentPharmacy.
  ///
  /// In ar, this message translates to:
  /// **'الصيدلية'**
  String get urgentPharmacy;

  /// No description provided for @urgentArea.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة العامة'**
  String get urgentArea;

  /// No description provided for @urgentAreaHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الدقي'**
  String get urgentAreaHint;

  /// No description provided for @urgentStartTime.
  ///
  /// In ar, this message translates to:
  /// **'اختيار موعد بداية الوردية'**
  String get urgentStartTime;

  /// No description provided for @urgentStartTimeHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقتًا لا يقل عن 30 دقيقة من الآن وحتى يومين مستقبلًا.'**
  String get urgentStartTimeHelper;

  /// No description provided for @urgentChooseTime.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتحديد موعد البداية'**
  String get urgentChooseTime;

  /// No description provided for @urgentStartTimeMinError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون موعد بداية الوردية بعد 30 دقيقة على الأقل من الآن.'**
  String get urgentStartTimeMinError;

  /// No description provided for @urgentShiftDuration.
  ///
  /// In ar, this message translates to:
  /// **'مدة الوردية وموعد الانتهاء'**
  String get urgentShiftDuration;

  /// No description provided for @urgentPositionType.
  ///
  /// In ar, this message translates to:
  /// **'التغطية المطلوبة'**
  String get urgentPositionType;

  /// No description provided for @urgentPositionPharmacist.
  ///
  /// In ar, this message translates to:
  /// **'صيدلي'**
  String get urgentPositionPharmacist;

  /// No description provided for @urgentPositionManager.
  ///
  /// In ar, this message translates to:
  /// **'مدير مسئول'**
  String get urgentPositionManager;

  /// No description provided for @urgentShiftSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص توقيت الوردية'**
  String get urgentShiftSummary;

  /// No description provided for @urgentShiftFrom.
  ///
  /// In ar, this message translates to:
  /// **'موعد البداية'**
  String get urgentShiftFrom;

  /// No description provided for @urgentShiftTo.
  ///
  /// In ar, this message translates to:
  /// **'موعد الانتهاء'**
  String get urgentShiftTo;

  /// No description provided for @urgentDurationEndsAt.
  ///
  /// In ar, this message translates to:
  /// **'{duration} (حتى {endTime})'**
  String urgentDurationEndsAt(String duration, String endTime);

  /// No description provided for @urgentDuration2Help.
  ///
  /// In ar, this message translates to:
  /// **'ورديات الصباح أو المساء القصيرة (مثال: 9 ص – 11 ص).'**
  String get urgentDuration2Help;

  /// No description provided for @urgentDuration4Help.
  ///
  /// In ar, this message translates to:
  /// **'نصف يوم عمل (مثال: 9 ص – 1 م).'**
  String get urgentDuration4Help;

  /// No description provided for @urgentDuration8Help.
  ///
  /// In ar, this message translates to:
  /// **'يوم عمل كامل (مثال: 9 ص – 5 م). الأنسب لتغطية التفتيش.'**
  String get urgentDuration8Help;

  /// No description provided for @urgentDuration12Help.
  ///
  /// In ar, this message translates to:
  /// **'وردية ممتدة 12 ساعة (مثال: 9 ص – 9 م).'**
  String get urgentDuration12Help;

  /// No description provided for @urgentDurationDays.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{يوم واحد} =2{يومان} other{{days} أيام}}'**
  String urgentDurationDays(int days);

  /// No description provided for @urgentMultiDayHelp.
  ///
  /// In ar, this message translates to:
  /// **'تغطية ممتدة لأكثر من يوم، ويظهر موعد الانتهاء الكامل قبل الإرسال.'**
  String get urgentMultiDayHelp;

  /// No description provided for @urgentOfferedFee.
  ///
  /// In ar, this message translates to:
  /// **'الأجر المعروض بالجنيه'**
  String get urgentOfferedFee;

  /// No description provided for @urgentFeeHelper.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن يكون بين 200 و2000 جنيه (بمعدل 50 جنيه لكل خطوة). يتفق صاحب الصيدلية والصيدلي على الأجر مباشرة.'**
  String get urgentFeeHelper;

  /// No description provided for @urgentRequestFee.
  ///
  /// In ar, this message translates to:
  /// **'الأجر: {amount} ج.م'**
  String urgentRequestFee(String amount);

  /// No description provided for @urgentRequestDurationLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدة: {hours}'**
  String urgentRequestDurationLabel(Object hours);

  /// No description provided for @urgentReviewSubmit.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة وإرسال'**
  String get urgentReviewSubmit;

  /// No description provided for @urgentPaymentPending.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار تأكيد الدفع'**
  String get urgentPaymentPending;

  /// No description provided for @urgentPaymentReference.
  ///
  /// In ar, this message translates to:
  /// **'الرقم المرجعي للدفع'**
  String get urgentPaymentReference;

  /// No description provided for @urgentPaymentInstruction.
  ///
  /// In ar, this message translates to:
  /// **'يصبح طلبك مباشرًا بعد تأكيد الأدمن للدفع.'**
  String get urgentPaymentInstruction;

  /// No description provided for @urgentCopyReference.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرقم المرجعي'**
  String get urgentCopyReference;

  /// No description provided for @urgentMyRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي العاجلة'**
  String get urgentMyRequests;

  /// No description provided for @urgentOwnerApplicantsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتقدمون للطلبات العاجلة'**
  String get urgentOwnerApplicantsTitle;

  /// No description provided for @urgentOwnerApplicantsShowMore.
  ///
  /// In ar, this message translates to:
  /// **'عرض المزيد'**
  String get urgentOwnerApplicantsShowMore;

  /// No description provided for @urgentOwnerApplicantsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم يتقدم أي صيدلي لهذا الطلب بعد.'**
  String get urgentOwnerApplicantsEmpty;

  /// No description provided for @urgentSuccessfulRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي الناجحة'**
  String get urgentSuccessfulRequests;

  /// No description provided for @urgentExpandCount.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل ({count})'**
  String urgentExpandCount(int count);

  /// No description provided for @urgentCollapse.
  ///
  /// In ar, this message translates to:
  /// **'طي السجل'**
  String get urgentCollapse;

  /// No description provided for @urgentDeleteHistory.
  ///
  /// In ar, this message translates to:
  /// **'حذف السجل'**
  String get urgentDeleteHistory;

  /// No description provided for @urgentDeleteHistoryConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف هذا السجل من هذا الجهاز فقط. هل تريد المتابعة؟'**
  String get urgentDeleteHistoryConfirm;

  /// No description provided for @urgentAdjustFee.
  ///
  /// In ar, this message translates to:
  /// **'ضبط المقابل'**
  String get urgentAdjustFee;

  /// No description provided for @urgentContactPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 01012345678'**
  String get urgentContactPhoneHint;

  /// No description provided for @urgentChooseApplicant.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الصيدلي'**
  String get urgentChooseApplicant;

  /// No description provided for @urgentChooseConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد اختيار الصيدلي'**
  String get urgentChooseConfirmTitle;

  /// No description provided for @urgentChooseConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد اختيار {name}؟ سيُغلق الطلب أمام باقي المتقدمين، ولا يمكن إلغاء الاختيار بعد ذلك.'**
  String urgentChooseConfirmBody(String name);

  /// No description provided for @urgentApplicantDetails.
  ///
  /// In ar, this message translates to:
  /// **'سنة التخرج: {year}\nوقت الوصول المتوقع: {minutes} دقيقة'**
  String urgentApplicantDetails(int year, int minutes);

  /// No description provided for @urgentCancelRequest.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get urgentCancelRequest;

  /// No description provided for @urgentCancelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إلغاء الطلب؟ تتحدد أهلية الاسترداد حسب وجود ردود من الصيادلة.'**
  String get urgentCancelConfirm;

  /// No description provided for @urgentAdminTitle.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعات الطلبات العاجلة'**
  String get urgentAdminTitle;

  /// No description provided for @urgentAwaitingPayments.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار الدفع'**
  String get urgentAwaitingPayments;

  /// No description provided for @urgentRefundsDue.
  ///
  /// In ar, this message translates to:
  /// **'مستحقات الاسترداد'**
  String get urgentRefundsDue;

  /// No description provided for @urgentConfirmPayment.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدفع'**
  String get urgentConfirmPayment;

  /// No description provided for @urgentMarkRefunded.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كمُسترد'**
  String get urgentMarkRefunded;

  /// No description provided for @urgentAdminEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عناصر في هذه القائمة.'**
  String get urgentAdminEmpty;

  /// No description provided for @urgentNotificationCategory.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات العاجلة'**
  String get urgentNotificationCategory;

  /// No description provided for @urgentGenericError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الطلب العاجل. حاول مرة أخرى.'**
  String get urgentGenericError;

  /// No description provided for @urgentNotVerifiedError.
  ///
  /// In ar, this message translates to:
  /// **'يلزم توثيق صيدلي ساري للرد على الطلب.'**
  String get urgentNotVerifiedError;

  /// No description provided for @urgentExpiredError.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب لم يعد متاحًا.'**
  String get urgentExpiredError;

  /// No description provided for @urgentConsentError.
  ///
  /// In ar, this message translates to:
  /// **'يلزم الموافقة قبل إرسال الرد.'**
  String get urgentConsentError;

  /// No description provided for @urgentInvalidFormError.
  ///
  /// In ar, this message translates to:
  /// **'راجع المنطقة ووقت البداية والمدة والأجر المعروض.'**
  String get urgentInvalidFormError;

  /// No description provided for @urgentActiveExistsError.
  ///
  /// In ar, this message translates to:
  /// **'يوجد طلب نشط بالفعل لهذه الصيدلية.'**
  String get urgentActiveExistsError;

  /// No description provided for @urgentTooManyError.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد اليومي. حاول لاحقًا.'**
  String get urgentTooManyError;

  /// No description provided for @urgentMyResponses.
  ///
  /// In ar, this message translates to:
  /// **'ردودي على الطلبات العاجلة'**
  String get urgentMyResponses;

  /// No description provided for @urgentChosen.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيارك'**
  String get urgentChosen;

  /// No description provided for @urgentWaiting.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار اختيار الصيدلية'**
  String get urgentWaiting;

  /// No description provided for @urgentNotChosen.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار صيدلي آخر'**
  String get urgentNotChosen;

  /// No description provided for @urgentContact.
  ///
  /// In ar, this message translates to:
  /// **'بيانات التواصل'**
  String get urgentContact;

  /// No description provided for @urgentCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get urgentCall;

  /// No description provided for @urgentCopyPhone.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرقم'**
  String get urgentCopyPhone;

  /// No description provided for @urgentContactUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تظهر بيانات التواصل بعد المطابقة فقط.'**
  String get urgentContactUnavailable;

  /// No description provided for @urgentMarkCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تمت التغطية'**
  String get urgentMarkCompleted;

  /// No description provided for @urgentMarkNoShow.
  ///
  /// In ar, this message translates to:
  /// **'الصيدلي لم يحضر'**
  String get urgentMarkNoShow;

  /// No description provided for @urgentWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب الرد'**
  String get urgentWithdraw;

  /// No description provided for @urgentStatusMatched.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيار الصيدلي'**
  String get urgentStatusMatched;

  /// No description provided for @urgentStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهى'**
  String get urgentStatusExpired;

  /// No description provided for @urgentStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get urgentStatusCancelled;

  /// No description provided for @urgentStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get urgentStatusCompleted;

  /// No description provided for @urgentStatusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'الصيدلي لم يحضر'**
  String get urgentStatusNoShow;

  /// No description provided for @urgentStatusWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب الرد'**
  String get urgentStatusWithdrawn;

  /// No description provided for @urgentLiveCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مباشر'**
  String urgentLiveCount(int count);

  /// No description provided for @urgentSoonestExpiry.
  ///
  /// In ar, this message translates to:
  /// **'أقرب طلب يُغلق خلال {minutes} د'**
  String urgentSoonestExpiry(int minutes);

  /// No description provided for @urgentContactPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل'**
  String get urgentContactPhone;

  /// No description provided for @urgentOptionalContactPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم التواصل إذا لم يكن مسجلًا بالحساب'**
  String get urgentOptionalContactPhone;

  /// No description provided for @urgentPaymentConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد استلام {amount} ج.م للمرجع {reference}؟'**
  String urgentPaymentConfirm(String amount, String reference);

  /// No description provided for @urgentRefundConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد رد {amount} ج.م للمرجع {reference}؟'**
  String urgentRefundConfirm(String amount, String reference);

  /// No description provided for @urgentWrongRoleError.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب غير مؤهل لتنفيذ هذا الإجراء العاجل.'**
  String get urgentWrongRoleError;

  /// No description provided for @urgentPharmacyMissingError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على الصيدلية المحددة.'**
  String get urgentPharmacyMissingError;

  /// No description provided for @urgentPharmacyUnverifiedError.
  ///
  /// In ar, this message translates to:
  /// **'وثّق الصيدلية قبل إنشاء طلب عاجل.'**
  String get urgentPharmacyUnverifiedError;

  /// No description provided for @urgentPharmacyLocationError.
  ///
  /// In ar, this message translates to:
  /// **'حدد موقع الصيدلية قبل إنشاء طلب عاجل.'**
  String get urgentPharmacyLocationError;

  /// No description provided for @urgentPharmacySuspendedError.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصيدلية موقوفة حاليًا.'**
  String get urgentPharmacySuspendedError;

  /// No description provided for @urgentContactPhoneError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم تواصل مصريًا صحيحًا.'**
  String get urgentContactPhoneError;

  /// No description provided for @urgentAlreadyRespondedError.
  ///
  /// In ar, this message translates to:
  /// **'لقد رددت على هذا الطلب بالفعل.'**
  String get urgentAlreadyRespondedError;

  /// No description provided for @urgentOwnRequestError.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك الرد على طلب صيدليتك.'**
  String get urgentOwnRequestError;

  /// No description provided for @urgentForbiddenError.
  ///
  /// In ar, this message translates to:
  /// **'جلستك الآمنة لا تسمح بهذا الإجراء. سجّل الدخول مجددًا وأكمل التحقق.'**
  String get urgentForbiddenError;

  /// No description provided for @fawaterakPayOnline.
  ///
  /// In ar, this message translates to:
  /// **'الدفع الإلكتروني الآن'**
  String get fawaterakPayOnline;

  /// No description provided for @fawaterakCompletePayment.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الدفع'**
  String get fawaterakCompletePayment;

  /// No description provided for @fawaterakSecureCheckout.
  ///
  /// In ar, this message translates to:
  /// **'الدفع الإلكتروني الآمن'**
  String get fawaterakSecureCheckout;

  /// No description provided for @fawaterakConnecting.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الاتصال ببوابة الدفع الآمنة...'**
  String get fawaterakConnecting;

  /// No description provided for @fawaterakVerifyingPayment.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحقق من حالة الدفع...'**
  String get fawaterakVerifyingPayment;

  /// No description provided for @fawaterakConfirmationDelayedTitle.
  ///
  /// In ar, this message translates to:
  /// **'الدفع قيد التأكيد'**
  String get fawaterakConfirmationDelayedTitle;

  /// No description provided for @fawaterakConfirmationDelayedBody.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام نتيجة العملية، لكن تأكيدها من بوابة الدفع يستغرق وقتًا أطول من المعتاد. لن يتم خصم محاولة جديدة، ويمكنك التحقق مرة أخرى أو الرجوع إلى طلباتك.'**
  String get fawaterakConfirmationDelayedBody;

  /// No description provided for @fawaterakCheckAgain.
  ///
  /// In ar, this message translates to:
  /// **'التحقق مرة أخرى'**
  String get fawaterakCheckAgain;

  /// No description provided for @fawaterakReturnToRequests.
  ///
  /// In ar, this message translates to:
  /// **'الرجوع إلى طلباتي'**
  String get fawaterakReturnToRequests;

  /// No description provided for @fawaterakPaymentPendingConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'عملية الدفع قيد التأكيد. يمكنك متابعة حالتها من طلباتك.'**
  String get fawaterakPaymentPendingConfirmation;

  /// No description provided for @fawaterakPaymentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الدفع بنجاح وأصبح طلبك مباشرًا الآن.'**
  String get fawaterakPaymentSuccess;

  /// No description provided for @fawaterakPaymentFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشلت عملية الدفع الإلكتروني. يمكنك المحاولة مرة أخرى.'**
  String get fawaterakPaymentFailed;

  /// No description provided for @fawaterakPaymentCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء عملية الدفع.'**
  String get fawaterakPaymentCancelled;

  /// No description provided for @fawaterakCancelDialogTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء عملية الدفع؟'**
  String get fawaterakCancelDialogTitle;

  /// No description provided for @fawaterakCancelDialogBody.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رغبتك في إلغاء عملية الدفع والرجوع لشاشة الطلب؟'**
  String get fawaterakCancelDialogBody;

  /// No description provided for @fawaterakContinuePayment.
  ///
  /// In ar, this message translates to:
  /// **'استكمال الدفع'**
  String get fawaterakContinuePayment;

  /// No description provided for @fawaterakConfirmCancel.
  ///
  /// In ar, this message translates to:
  /// **'نعم، إلغاء'**
  String get fawaterakConfirmCancel;

  /// No description provided for @fawaterakRefreshTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تحديث وتحقق من الدفع'**
  String get fawaterakRefreshTooltip;

  /// No description provided for @fawaterakInvoicePreparing.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تجهيز رابط الدفع الإلكتروني...'**
  String get fawaterakInvoicePreparing;

  /// No description provided for @roleLegalConsultantTitle.
  ///
  /// In ar, this message translates to:
  /// **'مستشار مهني'**
  String get roleLegalConsultantTitle;

  /// No description provided for @roleLegalConsultantSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'محامٍ مقيد بالنقابة'**
  String get roleLegalConsultantSubtitle;

  /// No description provided for @roleLegalConsultantDesc.
  ///
  /// In ar, this message translates to:
  /// **'قدّم استشارات مهنية لأصحاب الصيدليات الموثقين.'**
  String get roleLegalConsultantDesc;

  /// No description provided for @roleLegalConsultantTagVerified.
  ///
  /// In ar, this message translates to:
  /// **'توثيق القيد'**
  String get roleLegalConsultantTagVerified;

  /// No description provided for @roleLegalConsultantTagSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'تخصصات مهنية'**
  String get roleLegalConsultantTagSpecialties;

  /// No description provided for @legalRegistrationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل مستشار مهني'**
  String get legalRegistrationTitle;

  /// No description provided for @legalFullNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل ببطاقة النقابة'**
  String get legalFullNameLabel;

  /// No description provided for @legalFullNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الرباعي كما هو مطبوع بالبطاقة'**
  String get legalFullNameHint;

  /// No description provided for @legalBarNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد بالنقابة'**
  String get legalBarNumberLabel;

  /// No description provided for @legalBarBranchLabel.
  ///
  /// In ar, this message translates to:
  /// **'فرع النقابة'**
  String get legalBarBranchLabel;

  /// No description provided for @legalBarGradeLabel.
  ///
  /// In ar, this message translates to:
  /// **'درجة القيد'**
  String get legalBarGradeLabel;

  /// No description provided for @legalFirstRegistrationYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة القيد الأولى'**
  String get legalFirstRegistrationYearLabel;

  /// No description provided for @legalSpecialtiesLabel.
  ///
  /// In ar, this message translates to:
  /// **'التخصصات (1–5)'**
  String get legalSpecialtiesLabel;

  /// No description provided for @legalSpecialtiesHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر من تخصص واحد إلى خمسة'**
  String get legalSpecialtiesHint;

  /// No description provided for @legalBioLabel.
  ///
  /// In ar, this message translates to:
  /// **'نبذة مختصرة'**
  String get legalBioLabel;

  /// No description provided for @legalBioHint.
  ///
  /// In ar, this message translates to:
  /// **'أعمل في مجال المحاماة، وأهتم بتقديم استشارات واضحة ومتابعة القضايا باهتمام. أحرص على فهم احتياجات كل موكل ومساعدته في الوصول إلى الحل المناسب.'**
  String get legalBioHint;

  /// No description provided for @legalHourlyRateLabel.
  ///
  /// In ar, this message translates to:
  /// **'سعر الساعة (جنيه)'**
  String get legalHourlyRateLabel;

  /// No description provided for @legalHourlyRateHint.
  ///
  /// In ar, this message translates to:
  /// **'من 100 إلى 10,000 جنيه'**
  String get legalHourlyRateHint;

  /// No description provided for @legalConsentPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على شروط المستشار المهني (نص مؤقت لحين المراجعة المهنية).'**
  String get legalConsentPlaceholder;

  /// No description provided for @legalGradeUnderTraining.
  ///
  /// In ar, this message translates to:
  /// **'تحت التمرين'**
  String get legalGradeUnderTraining;

  /// No description provided for @legalGradePrimary.
  ///
  /// In ar, this message translates to:
  /// **'ابتدائي'**
  String get legalGradePrimary;

  /// No description provided for @legalGradeAppeal.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get legalGradeAppeal;

  /// No description provided for @legalGradeCassation.
  ///
  /// In ar, this message translates to:
  /// **'نقض'**
  String get legalGradeCassation;

  /// No description provided for @legalErrorUnauthorized.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تسجيل الدخول والمحاولة مرة أخرى.'**
  String get legalErrorUnauthorized;

  /// No description provided for @legalErrorProfileMissing.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على ملفك الشخصي.'**
  String get legalErrorProfileMissing;

  /// No description provided for @legalErrorInvalidName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الرباعي المثبت ببطاقة النقابة.'**
  String get legalErrorInvalidName;

  /// No description provided for @legalErrorInvalidBarNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم قيد صحيحًا.'**
  String get legalErrorInvalidBarNumber;

  /// No description provided for @legalErrorUnknownReference.
  ///
  /// In ar, this message translates to:
  /// **'أحد الاختيارات لم يعد متاحًا.'**
  String get legalErrorUnknownReference;

  /// No description provided for @legalErrorInvalidGrade.
  ///
  /// In ar, this message translates to:
  /// **'اختر درجة قيد صحيحة.'**
  String get legalErrorInvalidGrade;

  /// No description provided for @legalErrorInvalidSpecialties.
  ///
  /// In ar, this message translates to:
  /// **'اختر من تخصص واحد إلى خمسة تخصصات.'**
  String get legalErrorInvalidSpecialties;

  /// No description provided for @legalErrorInvalidBio.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا تتجاوز النبذة 300 حرف.'**
  String get legalErrorInvalidBio;

  /// No description provided for @legalErrorContactInfo.
  ///
  /// In ar, this message translates to:
  /// **'لا تضع بيانات تواصل في هذا النص.'**
  String get legalErrorContactInfo;

  /// No description provided for @legalErrorInvalidRate.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سعر ساعة من 100 إلى 10,000 جنيه.'**
  String get legalErrorInvalidRate;

  /// No description provided for @legalErrorConsentRequired.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة مطلوبة للمتابعة.'**
  String get legalErrorConsentRequired;

  /// No description provided for @legalErrorWrongRole.
  ///
  /// In ar, this message translates to:
  /// **'هذا الإجراء غير متاح لدور هذا الحساب.'**
  String get legalErrorWrongRole;

  /// No description provided for @consultantProofYearLabel.
  ///
  /// In ar, this message translates to:
  /// **'سنة إثبات الاشتراك'**
  String get consultantProofYearLabel;

  /// No description provided for @consultantProofYearHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر السنة المدونة على مستند إثبات الاشتراك.'**
  String get consultantProofYearHint;

  /// No description provided for @consultantBarDocument.
  ///
  /// In ar, this message translates to:
  /// **'بطاقة النقابة وإثبات الاشتراك'**
  String get consultantBarDocument;

  /// No description provided for @consultantSlotBarFront.
  ///
  /// In ar, this message translates to:
  /// **'وجه بطاقة النقابة'**
  String get consultantSlotBarFront;

  /// No description provided for @consultantSlotBarFrontDesc.
  ///
  /// In ar, this message translates to:
  /// **'صوّر وجه بطاقة النقابة بوضوح.'**
  String get consultantSlotBarFrontDesc;

  /// No description provided for @consultantSlotBarBack.
  ///
  /// In ar, this message translates to:
  /// **'ظهر بطاقة النقابة'**
  String get consultantSlotBarBack;

  /// No description provided for @consultantSlotBarBackDesc.
  ///
  /// In ar, this message translates to:
  /// **'صوّر ظهر بطاقة النقابة بوضوح.'**
  String get consultantSlotBarBackDesc;

  /// No description provided for @consultantSlotProof.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الاشتراك'**
  String get consultantSlotProof;

  /// No description provided for @consultantSlotProofDesc.
  ///
  /// In ar, this message translates to:
  /// **'ضع الورقة المكتوب عليها الرمز بجوار إثبات الاشتراك وصوّرهما معًا.'**
  String get consultantSlotProofDesc;

  /// No description provided for @consultantReasonProofNotCurrent.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الاشتراك ليس لسنة مقبولة.'**
  String get consultantReasonProofNotCurrent;

  /// No description provided for @consultantVerificationHomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يلزم التوثيق قبل ظهور ملفك في الدليل.'**
  String get consultantVerificationHomeSubtitle;

  /// No description provided for @consultantVerificationStart.
  ///
  /// In ar, this message translates to:
  /// **'وثّق هويتك النقابية'**
  String get consultantVerificationStart;

  /// No description provided for @consultantVerificationPending.
  ///
  /// In ar, this message translates to:
  /// **'التوثيق قيد المراجعة'**
  String get consultantVerificationPending;

  /// No description provided for @consultantVerificationRetry.
  ///
  /// In ar, this message translates to:
  /// **'حدّث مستندات التوثيق'**
  String get consultantVerificationRetry;

  /// No description provided for @consultantVerificationVerified.
  ///
  /// In ar, this message translates to:
  /// **'الهوية النقابية موثقة'**
  String get consultantVerificationVerified;

  /// No description provided for @adminQueueConsultantsTab.
  ///
  /// In ar, this message translates to:
  /// **'المستشارون المهنيون'**
  String get adminQueueConsultantsTab;

  /// No description provided for @adminKindLegalConsultant.
  ///
  /// In ar, this message translates to:
  /// **'مستشار مهني'**
  String get adminKindLegalConsultant;

  /// No description provided for @adminConsultantGrade.
  ///
  /// In ar, this message translates to:
  /// **'درجة القيد'**
  String get adminConsultantGrade;

  /// No description provided for @adminConsultantFirstYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة القيد الأولى'**
  String get adminConsultantFirstYear;

  /// No description provided for @adminReasonProofNotCurrent.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الاشتراك غير حالي'**
  String get adminReasonProofNotCurrent;

  /// No description provided for @adminConsultantCheckName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطابق لبطاقة النقابة'**
  String get adminConsultantCheckName;

  /// No description provided for @adminConsultantCheckNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم القيد مطابق'**
  String get adminConsultantCheckNumber;

  /// No description provided for @adminConsultantCheckPhotos.
  ///
  /// In ar, this message translates to:
  /// **'صور البطاقة والصورة الشخصية متطابقة'**
  String get adminConsultantCheckPhotos;

  /// No description provided for @adminConsultantCheckCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز صحيح ومكتوب بخط اليد في الصورة الشخصية والإثبات'**
  String get adminConsultantCheckCode;

  /// No description provided for @adminConsultantCheckProof.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الاشتراك حالي وأصلي'**
  String get adminConsultantCheckProof;

  /// No description provided for @consultantRenewalTitle.
  ///
  /// In ar, this message translates to:
  /// **'جدّد توثيق القيد'**
  String get consultantRenewalTitle;

  /// No description provided for @consultantRenewalSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية اعتمادك أو ستنتهي خلال 30 يومًا.'**
  String get consultantRenewalSubtitle;

  /// No description provided for @legalEntitlementsTitle.
  ///
  /// In ar, this message translates to:
  /// **'رصيد العروض'**
  String get legalEntitlementsTitle;

  /// No description provided for @legalTotalRemaining.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي العروض المتاحة: {count}'**
  String legalTotalRemaining(int count);

  /// No description provided for @legalFreeQuota.
  ///
  /// In ar, this message translates to:
  /// **'المجاني المتبقي: {remaining} من {total}'**
  String legalFreeQuota(int remaining, int total);

  /// No description provided for @legalFreeRemaining.
  ///
  /// In ar, this message translates to:
  /// **'العروض المجانية المتبقية: {count}'**
  String legalFreeRemaining(int count);

  /// No description provided for @legalFreeReset.
  ///
  /// In ar, this message translates to:
  /// **'يتجدد الرصيد المجاني {date}'**
  String legalFreeReset(String date);

  /// No description provided for @legalResetNotApplicable.
  ///
  /// In ar, this message translates to:
  /// **'لم يُستخدم أي عرض مجاني بعد'**
  String get legalResetNotApplicable;

  /// No description provided for @legalSubscriptionRemaining.
  ///
  /// In ar, this message translates to:
  /// **'عروض الاشتراك المتبقية: {count}'**
  String legalSubscriptionRemaining(int count);

  /// No description provided for @legalRequestsCount.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الجديدة: {count}'**
  String legalRequestsCount(int count);

  /// No description provided for @legalConsultantRequestsTab.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات'**
  String get legalConsultantRequestsTab;

  /// No description provided for @legalConsultantMyProposalsTab.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get legalConsultantMyProposalsTab;

  /// No description provided for @legalLatestUrgentTitle.
  ///
  /// In ar, this message translates to:
  /// **'استشارة عاجلة'**
  String get legalLatestUrgentTitle;

  /// No description provided for @legalLatestRequestsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحدث الاستشارات'**
  String get legalLatestRequestsTitle;

  /// No description provided for @legalConsultationPharmacyFallback.
  ///
  /// In ar, this message translates to:
  /// **'صيدلية'**
  String get legalConsultationPharmacyFallback;

  /// No description provided for @legalSearchRequests.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالعنوان أو الصيدلية أو الوصف'**
  String get legalSearchRequests;

  /// No description provided for @legalRequestsSearchEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد استشارات تطابق بحثك'**
  String get legalRequestsSearchEmpty;

  /// No description provided for @legalClearFilters.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفلاتر'**
  String get legalClearFilters;

  /// No description provided for @legalStatusShortlisted.
  ///
  /// In ar, this message translates to:
  /// **'على القائمة المختصرة'**
  String get legalStatusShortlisted;

  /// No description provided for @legalProposalFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الردود'**
  String get legalProposalFilterAll;

  /// No description provided for @legalProposalFilterSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get legalProposalFilterSubmitted;

  /// No description provided for @legalProposalFilterShortlisted.
  ///
  /// In ar, this message translates to:
  /// **'القائمة المختصرة'**
  String get legalProposalFilterShortlisted;

  /// No description provided for @legalProposalFilterChosen.
  ///
  /// In ar, this message translates to:
  /// **'تم اختياري'**
  String get legalProposalFilterChosen;

  /// No description provided for @legalProposalFilterRejected.
  ///
  /// In ar, this message translates to:
  /// **'تم الرفض'**
  String get legalProposalFilterRejected;

  /// No description provided for @legalProposalCharacterCount.
  ///
  /// In ar, this message translates to:
  /// **'{count}/1000'**
  String legalProposalCharacterCount(int count);

  /// No description provided for @legalDirectCount.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات المباشرة: {count}'**
  String legalDirectCount(int count);

  /// No description provided for @legalRequestsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الاستشارة المهنية'**
  String get legalRequestsTitle;

  /// No description provided for @legalDirectInquiriesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات المباشرة'**
  String get legalDirectInquiriesTitle;

  /// No description provided for @legalMyProposalsTitle.
  ///
  /// In ar, this message translates to:
  /// **'عروضي'**
  String get legalMyProposalsTitle;

  /// No description provided for @legalMyProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملفي المهني'**
  String get legalMyProfileTitle;

  /// No description provided for @legalRequestsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get legalRequestsEmpty;

  /// No description provided for @legalRequestsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر هنا الطلبات الجديدة المناسبة لتخصصاتك.'**
  String get legalRequestsEmptyBody;

  /// No description provided for @legalAllCategories.
  ///
  /// In ar, this message translates to:
  /// **'كل التخصصات'**
  String get legalAllCategories;

  /// No description provided for @legalAllGovernorates.
  ///
  /// In ar, this message translates to:
  /// **'كل المحافظات'**
  String get legalAllGovernorates;

  /// No description provided for @legalCategoryFilter.
  ///
  /// In ar, this message translates to:
  /// **'التخصص'**
  String get legalCategoryFilter;

  /// No description provided for @legalUrgentOnly.
  ///
  /// In ar, this message translates to:
  /// **'العاجلة فقط'**
  String get legalUrgentOnly;

  /// No description provided for @legalUrgent.
  ///
  /// In ar, this message translates to:
  /// **'عاجل'**
  String get legalUrgent;

  /// No description provided for @legalNormal.
  ///
  /// In ar, this message translates to:
  /// **'عادي'**
  String get legalNormal;

  /// No description provided for @legalVerifyToView.
  ///
  /// In ar, this message translates to:
  /// **'وثّق هويتك لتتمكن من تقديم عرض'**
  String get legalVerifyToView;

  /// No description provided for @legalVerifyDetailsBody.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك الاطلاع على وصف الاستشارة، ويلزم توثيق القيد لتقديم عرض.'**
  String get legalVerifyDetailsBody;

  /// No description provided for @legalDirectNoQuota.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات المباشرة لا تخصم من رصيد العروض.'**
  String get legalDirectNoQuota;

  /// No description provided for @legalRequestDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get legalRequestDetailsTitle;

  /// No description provided for @legalProposalTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقديم عرض'**
  String get legalProposalTitle;

  /// No description provided for @legalProposalMessage.
  ///
  /// In ar, this message translates to:
  /// **'رسالة العرض'**
  String get legalProposalMessage;

  /// No description provided for @legalProposalConsent.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على مشاركة اسمي وخبرتي وتقييمي ورقم هاتفي مع مالك الصيدلية.'**
  String get legalProposalConsent;

  /// No description provided for @legalQuotaUsesFree.
  ///
  /// In ar, this message translates to:
  /// **'سيُستخدم عرض مجاني واحد.'**
  String get legalQuotaUsesFree;

  /// No description provided for @legalQuotaUsesSubscription.
  ///
  /// In ar, this message translates to:
  /// **'سيُستخدم عرض واحد من الاشتراك.'**
  String get legalQuotaUsesSubscription;

  /// No description provided for @legalSendProposal.
  ///
  /// In ar, this message translates to:
  /// **'إرسال العرض'**
  String get legalSendProposal;

  /// No description provided for @legalAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول وتقديم عرض'**
  String get legalAccept;

  /// No description provided for @legalDecline.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get legalDecline;

  /// No description provided for @legalProposalSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال العرض'**
  String get legalProposalSent;

  /// No description provided for @legalDeclinedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الاستشارة'**
  String get legalDeclinedSuccess;

  /// No description provided for @legalViewPlans.
  ///
  /// In ar, this message translates to:
  /// **'عرض الباقات'**
  String get legalViewPlans;

  /// No description provided for @legalProposalsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عروض بعد'**
  String get legalProposalsEmpty;

  /// No description provided for @legalProposalsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر عروضك المرسلة هنا.'**
  String get legalProposalsEmptyBody;

  /// No description provided for @legalStatusSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'مُرسل'**
  String get legalStatusSubmitted;

  /// No description provided for @legalStatusChosen.
  ///
  /// In ar, this message translates to:
  /// **'تم اختياره'**
  String get legalStatusChosen;

  /// No description provided for @legalStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'لم يُختر'**
  String get legalStatusRejected;

  /// No description provided for @legalStatusWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'مسحوب'**
  String get legalStatusWithdrawn;

  /// No description provided for @legalStatusDeclined.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get legalStatusDeclined;

  /// No description provided for @legalWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'سحب العرض'**
  String get legalWithdraw;

  /// No description provided for @legalMatchTitle.
  ///
  /// In ar, this message translates to:
  /// **'مطابقة الاستشارة المهنية'**
  String get legalMatchTitle;

  /// No description provided for @legalOwnerPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف المالك'**
  String get legalOwnerPhone;

  /// No description provided for @legalCallPhone.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get legalCallPhone;

  /// No description provided for @legalCopyPhone.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get legalCopyPhone;

  /// No description provided for @legalPhoneCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الرقم'**
  String get legalPhoneCopied;

  /// No description provided for @legalPharmacyLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصيدلية: {name}'**
  String legalPharmacyLabel(String name);

  /// No description provided for @legalAttachmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرفقات الحالة'**
  String get legalAttachmentsTitle;

  /// No description provided for @legalAttachmentPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page}'**
  String legalAttachmentPage(int page);

  /// No description provided for @legalNoAttachments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مرفقات'**
  String get legalNoAttachments;

  /// No description provided for @legalAttachmentsBackendUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لا يتيح عقد الخادم الحالي للتطبيق تحميل المرفقات بعد.'**
  String get legalAttachmentsBackendUnavailable;

  /// No description provided for @legalPublicPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة الملف العام'**
  String get legalPublicPreview;

  /// No description provided for @legalLockedBarFields.
  ///
  /// In ar, this message translates to:
  /// **'بيانات النقابة الموثقة (تغييرها يتطلب طلب توثيق جديد)'**
  String get legalLockedBarFields;

  /// No description provided for @legalRateValue.
  ///
  /// In ar, this message translates to:
  /// **'{rate} جنيه/ساعة'**
  String legalRateValue(int rate);

  /// No description provided for @legalReceivedReviews.
  ///
  /// In ar, this message translates to:
  /// **'التقييمات المستلمة'**
  String get legalReceivedReviews;

  /// No description provided for @legalNoReviewComment.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تعليق مكتوب'**
  String get legalNoReviewComment;

  /// No description provided for @legalPlansTitle.
  ///
  /// In ar, this message translates to:
  /// **'باقات المستشارين'**
  String get legalPlansTitle;

  /// No description provided for @legalPlansManual.
  ///
  /// In ar, this message translates to:
  /// **'هذه الباقات مؤقتة، والتفعيل يدوي حاليًا.'**
  String get legalPlansManual;

  /// No description provided for @legalPlanDetails.
  ///
  /// In ar, this message translates to:
  /// **'{proposals} عرضًا لمدة {days} يومًا'**
  String legalPlanDetails(int proposals, int days);

  /// No description provided for @legalLoadMore.
  ///
  /// In ar, this message translates to:
  /// **'تحميل المزيد'**
  String get legalLoadMore;

  /// No description provided for @legalSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get legalSave;

  /// No description provided for @legalServiceForbidden.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك الوصول إلى هذا الطلب.'**
  String get legalServiceForbidden;

  /// No description provided for @legalServiceNotVerified.
  ///
  /// In ar, this message translates to:
  /// **'يلزم توثيق الهوية أولًا.'**
  String get legalServiceNotVerified;

  /// No description provided for @legalServiceCredentialExpired.
  ///
  /// In ar, this message translates to:
  /// **'جدّد توثيق القيد لتقديم العروض.'**
  String get legalServiceCredentialExpired;

  /// No description provided for @legalServiceSuspended.
  ///
  /// In ar, this message translates to:
  /// **'ملف المستشار موقوف.'**
  String get legalServiceSuspended;

  /// No description provided for @legalServiceRequestNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على الطلب.'**
  String get legalServiceRequestNotFound;

  /// No description provided for @legalServiceRequestNotOpen.
  ///
  /// In ar, this message translates to:
  /// **'الطلب لم يعد مفتوحًا.'**
  String get legalServiceRequestNotOpen;

  /// No description provided for @legalServiceRequestExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الطلب.'**
  String get legalServiceRequestExpired;

  /// No description provided for @legalServiceInvalidState.
  ///
  /// In ar, this message translates to:
  /// **'الإجراء غير متاح في الحالة الحالية.'**
  String get legalServiceInvalidState;

  /// No description provided for @legalServiceInvalidProposal.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عرضًا واضحًا حتى 1000 حرف، دون رموز غير مسموحة.'**
  String get legalServiceInvalidProposal;

  /// No description provided for @legalServiceAlreadyProposed.
  ///
  /// In ar, this message translates to:
  /// **'قدمت عرضًا لهذا الطلب بالفعل.'**
  String get legalServiceAlreadyProposed;

  /// No description provided for @legalServiceCannotProposeOwn.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكنك تقديم عرض على طلبك.'**
  String get legalServiceCannotProposeOwn;

  /// No description provided for @legalServiceProposalLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصل الطلب إلى الحد الأقصى من العروض.'**
  String get legalServiceProposalLimit;

  /// No description provided for @legalServiceQuotaExhausted.
  ///
  /// In ar, this message translates to:
  /// **'نفد رصيد عروضك. راجع الباقات المتاحة.'**
  String get legalServiceQuotaExhausted;

  /// No description provided for @legalServiceProposalNotFound.
  ///
  /// In ar, this message translates to:
  /// **'تعذر العثور على العرض.'**
  String get legalServiceProposalNotFound;

  /// No description provided for @notificationCategoryLegalRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الاستشارة المهنية الجديدة'**
  String get notificationCategoryLegalRequests;

  /// No description provided for @notificationCategoryLegalUpdates.
  ///
  /// In ar, this message translates to:
  /// **'تحديثات الاستشارات المهنية'**
  String get notificationCategoryLegalUpdates;

  /// No description provided for @notificationLegalRequestTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب استشارة مهنية جديد'**
  String get notificationLegalRequestTitle;

  /// No description provided for @notificationLegalProposalTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحديث عرض مهني'**
  String get notificationLegalProposalTitle;

  /// No description provided for @notificationLegalReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم مهني جديد'**
  String get notificationLegalReviewTitle;

  /// No description provided for @notificationConsultantVerificationTitle.
  ///
  /// In ar, this message translates to:
  /// **'توثيق المستشار المهني'**
  String get notificationConsultantVerificationTitle;

  /// No description provided for @notificationLegalGenericBody.
  ///
  /// In ar, this message translates to:
  /// **'افتح ميد أركان لعرض التحديث.'**
  String get notificationLegalGenericBody;

  /// No description provided for @legalOwnerHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارة المهنية'**
  String get legalOwnerHomeTitle;

  /// No description provided for @legalOwnerHomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اطلب مساعدة مهنية أو راجع المستشارين المتاحين.'**
  String get legalOwnerHomeSubtitle;

  /// No description provided for @legalOwnerSelectPharmacy.
  ///
  /// In ar, this message translates to:
  /// **'اختر الصيدلية المرتبطة بهذه الاستشارة.'**
  String get legalOwnerSelectPharmacy;

  /// No description provided for @legalOwnerVerifyPharmacy.
  ///
  /// In ar, this message translates to:
  /// **'وثّق صيدلية أولًا'**
  String get legalOwnerVerifyPharmacy;

  /// No description provided for @legalOwnerVerifyPharmacyBody.
  ///
  /// In ar, this message translates to:
  /// **'يلزم وجود صيدلية موثقة لإنشاء استشارة مهنية.'**
  String get legalOwnerVerifyPharmacyBody;

  /// No description provided for @legalOwnerLimits.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات اليوم: {daily}؛ الطلبات المفتوحة المتاحة: {open}'**
  String legalOwnerLimits(int daily, int open);

  /// No description provided for @legalOwnerNewRequest.
  ///
  /// In ar, this message translates to:
  /// **'استشارة جديدة'**
  String get legalOwnerNewRequest;

  /// No description provided for @legalOwnerCategoryHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختر المجال المهني الأقرب لموضوع استشارتك.'**
  String get legalOwnerCategoryHelper;

  /// No description provided for @legalSpecialtyPharmacyLicensing.
  ///
  /// In ar, this message translates to:
  /// **'تراخيص الصيدليات والتنظيم الدوائي'**
  String get legalSpecialtyPharmacyLicensing;

  /// No description provided for @legalSpecialtyInspections.
  ///
  /// In ar, this message translates to:
  /// **'التفتيش والمحاضر الإدارية'**
  String get legalSpecialtyInspections;

  /// No description provided for @legalSpecialtyLeaseProperty.
  ///
  /// In ar, this message translates to:
  /// **'الإيجارات والعقارات'**
  String get legalSpecialtyLeaseProperty;

  /// No description provided for @legalSpecialtyEmploymentLabor.
  ///
  /// In ar, this message translates to:
  /// **'العمل والعمال'**
  String get legalSpecialtyEmploymentLabor;

  /// No description provided for @legalSpecialtyCompanies.
  ///
  /// In ar, this message translates to:
  /// **'الشركات والشراكات'**
  String get legalSpecialtyCompanies;

  /// No description provided for @legalSpecialtyTaxInsurance.
  ///
  /// In ar, this message translates to:
  /// **'الضرائب والتأمينات'**
  String get legalSpecialtyTaxInsurance;

  /// No description provided for @legalSpecialtyCommercialDisputes.
  ///
  /// In ar, this message translates to:
  /// **'المنازعات التجارية والتعويضات'**
  String get legalSpecialtyCommercialDisputes;

  /// No description provided for @legalSpecialtyDrugLaw.
  ///
  /// In ar, this message translates to:
  /// **'مجال الدواء والقضايا الجنائية'**
  String get legalSpecialtyDrugLaw;

  /// No description provided for @legalSpecialtyGeneralCivil.
  ///
  /// In ar, this message translates to:
  /// **'المجال المدني العام'**
  String get legalSpecialtyGeneralCivil;

  /// No description provided for @legalSpecialtyCvWriting.
  ///
  /// In ar, this message translates to:
  /// **'عمل سيرة ذاتية (CV)'**
  String get legalSpecialtyCvWriting;

  /// No description provided for @legalSpecialtyCareerAdvice.
  ///
  /// In ar, this message translates to:
  /// **'نصيحة في الكارير'**
  String get legalSpecialtyCareerAdvice;

  /// No description provided for @legalSpecialtyOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get legalSpecialtyOther;

  /// No description provided for @legalOwnerMyRequests.
  ///
  /// In ar, this message translates to:
  /// **'استشاراتي'**
  String get legalOwnerMyRequests;

  /// No description provided for @legalDirectoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'دليل المستشارين'**
  String get legalDirectoryTitle;

  /// No description provided for @legalDirectoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستشارون'**
  String get legalDirectoryEmpty;

  /// No description provided for @legalOwnerUrgentExplanation.
  ///
  /// In ar, this message translates to:
  /// **'العاجل مخصص لأمور مثل التفتيش المفاجئ أو التقرير الإداري العاجل.'**
  String get legalOwnerUrgentExplanation;

  /// No description provided for @legalOwnerTitle.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get legalOwnerTitle;

  /// No description provided for @legalOwnerTitleHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مراجعة عقد إيجار صيدلية'**
  String get legalOwnerTitleHint;

  /// No description provided for @legalOwnerTitleLengthError.
  ///
  /// In ar, this message translates to:
  /// **'اكتب عنوانًا واضحًا من 5 أحرف على الأقل.'**
  String get legalOwnerTitleLengthError;

  /// No description provided for @legalOwnerDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get legalOwnerDescription;

  /// No description provided for @legalOwnerDescriptionHint.
  ///
  /// In ar, this message translates to:
  /// **'اشرح المشكلة والنتيجة التي تريد الوصول إليها دون إضافة بيانات شخصية.'**
  String get legalOwnerDescriptionHint;

  /// No description provided for @legalOwnerDescriptionLengthError.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تفاصيل كافية من 20 حرفًا على الأقل.'**
  String get legalOwnerDescriptionLengthError;

  /// No description provided for @legalOwnerPrivacyWarning.
  ///
  /// In ar, this message translates to:
  /// **'لا تذكر أرقام الهوية أو الهواتف أو بيانات شخصية غير ضرورية.'**
  String get legalOwnerPrivacyWarning;

  /// No description provided for @legalOwnerContactPhoneOptional.
  ///
  /// In ar, this message translates to:
  /// **'هاتف التواصل (اختياري)'**
  String get legalOwnerContactPhoneOptional;

  /// No description provided for @legalOwnerContactPhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 01012345678'**
  String get legalOwnerContactPhoneHint;

  /// No description provided for @legalOwnerPublishDisabledHint.
  ///
  /// In ar, this message translates to:
  /// **'أكمل بيانات الاستشارة واختر الصيدلية الموثقة لإرسال الطلب.'**
  String get legalOwnerPublishDisabledHint;

  /// No description provided for @legalOwnerAttachments.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات (اختياري، حتى 8 صور)'**
  String get legalOwnerAttachments;

  /// No description provided for @legalOwnerAttachmentPickerHint.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك التقاط صورة أو اختيار صور من المعرض (اختياري).'**
  String get legalOwnerAttachmentPickerHint;

  /// No description provided for @legalOwnerAttachmentCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة بالكاميرا'**
  String get legalOwnerAttachmentCamera;

  /// No description provided for @legalOwnerAttachmentCameraBody.
  ///
  /// In ar, this message translates to:
  /// **'التقط مستندًا واحدًا الآن وتأكد أن النص واضح.'**
  String get legalOwnerAttachmentCameraBody;

  /// No description provided for @legalOwnerAttachmentGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار صور من المعرض'**
  String get legalOwnerAttachmentGallery;

  /// No description provided for @legalOwnerAttachmentGalleryBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر صورة واحدة أو عدة صور محفوظة على هاتفك.'**
  String get legalOwnerAttachmentGalleryBody;

  /// No description provided for @legalOwnerAttachmentSourceTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مرفقات'**
  String get legalOwnerAttachmentSourceTitle;

  /// No description provided for @legalOwnerAttachmentSourceBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر مصدر الصور. يمكنك مراجعتها وحذف أي صورة قبل النشر.'**
  String get legalOwnerAttachmentSourceBody;

  /// No description provided for @legalOwnerPreparingAttachments.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ رفع الصور…'**
  String get legalOwnerPreparingAttachments;

  /// No description provided for @legalOwnerNoAttachmentsSelected.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم اختيار أي صور.'**
  String get legalOwnerNoAttachmentsSelected;

  /// No description provided for @legalOwnerAttachmentsReady.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة {count} صورة. راجعها قبل النشر.'**
  String legalOwnerAttachmentsReady(int count);

  /// No description provided for @legalOwnerAttachmentPickError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الكاميرا أو المعرض. تحقق من الصلاحيات وحاول مجددًا.'**
  String get legalOwnerAttachmentPickError;

  /// No description provided for @legalOwnerAttachmentCompressionError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تجهيز صورة أو أكثر. اختر صورة أخرى وحاول مجددًا.'**
  String get legalOwnerAttachmentCompressionError;

  /// No description provided for @legalOwnerImagePickerDependency.
  ///
  /// In ar, this message translates to:
  /// **'دعم المعرض يحتاج إضافة image_picker المقترحة.'**
  String get legalOwnerImagePickerDependency;

  /// No description provided for @legalOwnerPublish.
  ///
  /// In ar, this message translates to:
  /// **'نشر الطلب'**
  String get legalOwnerPublish;

  /// No description provided for @legalOwnerPublishSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الاستشارة بنجاح.'**
  String get legalOwnerPublishSuccess;

  /// No description provided for @legalOwnerRequestsFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الاستشارات'**
  String get legalOwnerRequestsFilterAll;

  /// No description provided for @legalOwnerRequestsFilterOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get legalOwnerRequestsFilterOpen;

  /// No description provided for @legalOwnerRequestsFilterCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get legalOwnerRequestsFilterCancelled;

  /// No description provided for @legalOwnerRequestsFilterExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهية'**
  String get legalOwnerRequestsFilterExpired;

  /// No description provided for @legalOwnerRequestsFilterEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد استشارات بهذه الحالة'**
  String get legalOwnerRequestsFilterEmptyTitle;

  /// No description provided for @legalOwnerRequestsFilterEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'جرّب اختيار حالة أخرى.'**
  String get legalOwnerRequestsFilterEmptyBody;

  /// No description provided for @legalOwnerStatusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get legalOwnerStatusOpen;

  /// No description provided for @legalOwnerStatusMatched.
  ///
  /// In ar, this message translates to:
  /// **'تمت المطابقة'**
  String get legalOwnerStatusMatched;

  /// No description provided for @legalOwnerStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get legalOwnerStatusCompleted;

  /// No description provided for @legalOwnerStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get legalOwnerStatusCancelled;

  /// No description provided for @legalOwnerStatusExpired.
  ///
  /// In ar, this message translates to:
  /// **'منتهي'**
  String get legalOwnerStatusExpired;

  /// No description provided for @legalOwnerOpenStep.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار العروض'**
  String get legalOwnerOpenStep;

  /// No description provided for @legalOwnerMatchedStep.
  ///
  /// In ar, this message translates to:
  /// **'تم تبادل بيانات التواصل'**
  String get legalOwnerMatchedStep;

  /// No description provided for @legalOwnerCompletedStep.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للتقييم'**
  String get legalOwnerCompletedStep;

  /// No description provided for @legalOwnerProposals.
  ///
  /// In ar, this message translates to:
  /// **'المتقدمون للاستشارة'**
  String get legalOwnerProposals;

  /// No description provided for @legalOwnerTrackingTitle.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get legalOwnerTrackingTitle;

  /// No description provided for @legalOwnerProposalsHelper.
  ///
  /// In ar, this message translates to:
  /// **'راجع المتقدمين واختر المستشار الأنسب لاستشارتك.'**
  String get legalOwnerProposalsHelper;

  /// No description provided for @legalOwnerProposalsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عروض حتى الآن. ستظهر هنا فور وصولها.'**
  String get legalOwnerProposalsEmpty;

  /// No description provided for @legalOwnerAttachmentCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مرفق'**
  String legalOwnerAttachmentCount(int count);

  /// No description provided for @legalOwnerYears.
  ///
  /// In ar, this message translates to:
  /// **'سنوات'**
  String get legalOwnerYears;

  /// No description provided for @legalNoRatings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تقييمات بعد'**
  String get legalNoRatings;

  /// No description provided for @legalNewConsultant.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get legalNewConsultant;

  /// No description provided for @legalOwnerChoose.
  ///
  /// In ar, this message translates to:
  /// **'اختيار المستشار'**
  String get legalOwnerChoose;

  /// No description provided for @legalOwnerShortlist.
  ///
  /// In ar, this message translates to:
  /// **'إضافة للقائمة المختصرة'**
  String get legalOwnerShortlist;

  /// No description provided for @legalOwnerShortlistSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة العرض للقائمة المختصرة'**
  String get legalOwnerShortlistSuccess;

  /// No description provided for @legalOwnerChooseWarning.
  ///
  /// In ar, this message translates to:
  /// **'اختيار المستشار يغلق الطلب ويبادل بيانات التواصل معه.'**
  String get legalOwnerChooseWarning;

  /// No description provided for @legalOwnerCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get legalOwnerCancel;

  /// No description provided for @legalOwnerCancelWarning.
  ///
  /// In ar, this message translates to:
  /// **'الإلغاء يغلق الطلب ويرفض العروض المعلقة.'**
  String get legalOwnerCancelWarning;

  /// No description provided for @legalOwnerRefresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get legalOwnerRefresh;

  /// No description provided for @legalOwnerMarkDone.
  ///
  /// In ar, this message translates to:
  /// **'تمت الاستشارة'**
  String get legalOwnerMarkDone;

  /// No description provided for @legalOwnerReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم الاستشارة'**
  String get legalOwnerReviewTitle;

  /// No description provided for @legalOwnerReviewComment.
  ///
  /// In ar, this message translates to:
  /// **'التعليق'**
  String get legalOwnerReviewComment;

  /// No description provided for @legalOwnerSubmitReview.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقييم'**
  String get legalOwnerSubmitReview;

  /// No description provided for @legalOwnerSendInquiry.
  ///
  /// In ar, this message translates to:
  /// **'إرسال استفسار'**
  String get legalOwnerSendInquiry;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navJobs.
  ///
  /// In ar, this message translates to:
  /// **'الوظائف'**
  String get navJobs;

  /// No description provided for @navUrgent.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات العاجلة'**
  String get navUrgent;

  /// No description provided for @navProfile.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navProfile;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد حذف الحساب'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رغبتك في حذف حسابك نهائياً؟ سيتم حذف جميع بياناتك وسجلاتك وملفات التوثيق بشكل نهائي ولا يمكن التراجع عن هذا الإجراء.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountButton.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائياً'**
  String get deleteAccountButton;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الحساب بنجاح'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الحساب، يرجى المحاولة لاحقاً'**
  String get deleteAccountError;

  /// No description provided for @profileTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get profileTitle;

  /// No description provided for @profilePersonalDetails.
  ///
  /// In ar, this message translates to:
  /// **'البيانات الشخصية'**
  String get profilePersonalDetails;

  /// No description provided for @supportTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get supportTitle;

  /// No description provided for @supportSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطريقة الأنسب للتواصل مع فريق دعم ميد أركان.'**
  String get supportSubtitle;

  /// No description provided for @supportWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get supportWhatsApp;

  /// No description provided for @supportEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get supportEmail;

  /// No description provided for @supportWhatsAppUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح واتساب.'**
  String get supportWhatsAppUnavailable;

  /// No description provided for @supportEmailUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد تطبيق بريد إلكتروني متاح.'**
  String get supportEmailUnavailable;

  /// No description provided for @profileRoles.
  ///
  /// In ar, this message translates to:
  /// **'الأدوار المسجلة'**
  String get profileRoles;

  /// No description provided for @profilePreferences.
  ///
  /// In ar, this message translates to:
  /// **'تفضيلات التطبيق'**
  String get profilePreferences;

  /// No description provided for @profileLanguage.
  ///
  /// In ar, this message translates to:
  /// **'لغة التطبيق'**
  String get profileLanguage;

  /// No description provided for @profileLanguageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get profileLanguageArabic;

  /// No description provided for @profileLanguageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get profileLanguageEnglish;

  /// No description provided for @profileTheme.
  ///
  /// In ar, this message translates to:
  /// **'مظهر التطبيق'**
  String get profileTheme;

  /// No description provided for @profileThemeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الجهاز'**
  String get profileThemeSystem;

  /// No description provided for @profileThemeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get profileThemeLight;

  /// No description provided for @profileThemeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get profileThemeDark;

  /// No description provided for @urgentFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get urgentFilterAll;

  /// No description provided for @urgentFilterChosen.
  ///
  /// In ar, this message translates to:
  /// **'تم اختياري'**
  String get urgentFilterChosen;

  /// No description provided for @urgentFilterPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get urgentFilterPending;

  /// No description provided for @urgentChosenBadge.
  ///
  /// In ar, this message translates to:
  /// **'تم اختيارك لهذه التغطية'**
  String get urgentChosenBadge;

  /// No description provided for @urgentAvailableRequestsTab.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المتاحة'**
  String get urgentAvailableRequestsTab;

  /// No description provided for @urgentMyResponsesTab.
  ///
  /// In ar, this message translates to:
  /// **'ردودي'**
  String get urgentMyResponsesTab;

  /// No description provided for @urgentResponsesEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ردود بعد'**
  String get urgentResponsesEmptyTitle;

  /// No description provided for @urgentResponsesEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر ردودك على طلبات التغطية العاجلة هنا.'**
  String get urgentResponsesEmptyBody;

  /// No description provided for @urgentResponsesFilteredEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ردود مطابقة'**
  String get urgentResponsesFilteredEmptyTitle;

  /// No description provided for @urgentResponsesFilteredEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'جرب اختيار فلتر آخر لعرض ردودك.'**
  String get urgentResponsesFilteredEmptyBody;

  /// No description provided for @urgentWithdrawConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'سحب الرد؟'**
  String get urgentWithdrawConfirmTitle;

  /// No description provided for @urgentWithdrawConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من رغبتك في سحب ردك؟ سيتم إشعار الصيدلية.'**
  String get urgentWithdrawConfirmBody;

  /// No description provided for @urgentMyResponsesSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'ردودي على الطلبات العاجلة'**
  String get urgentMyResponsesSectionTitle;

  /// No description provided for @urgentBrowseAction.
  ///
  /// In ar, this message translates to:
  /// **'تصفح الطلبات العاجلة'**
  String get urgentBrowseAction;

  /// No description provided for @urgentViewAllResponses.
  ///
  /// In ar, this message translates to:
  /// **'عرض جميع الردود'**
  String get urgentViewAllResponses;

  /// No description provided for @urgentResponseProgressTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسار الرد'**
  String get urgentResponseProgressTitle;

  /// No description provided for @urgentResponseSentStep.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرد'**
  String get urgentResponseSentStep;

  /// No description provided for @urgentResponseReviewStep.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الصيدلية'**
  String get urgentResponseReviewStep;

  /// No description provided for @urgentResponseResultStep.
  ///
  /// In ar, this message translates to:
  /// **'النتيجة'**
  String get urgentResponseResultStep;

  /// No description provided for @urgentResponseSentHint.
  ///
  /// In ar, this message translates to:
  /// **'وصل ردك إلى صاحب الطلب وهو الآن قيد المراجعة.'**
  String get urgentResponseSentHint;

  /// No description provided for @urgentResponseChosenHint.
  ///
  /// In ar, this message translates to:
  /// **'اختارك صاحب الطلب لتغطية الفترة العاجلة.'**
  String get urgentResponseChosenHint;

  /// No description provided for @urgentResponseRejectedHint.
  ///
  /// In ar, this message translates to:
  /// **'اختار صاحب الطلب صيدليًا آخر لهذه الفترة.'**
  String get urgentResponseRejectedHint;

  /// No description provided for @urgentResponseWithdrawnHint.
  ///
  /// In ar, this message translates to:
  /// **'تم سحب ردك من هذا الطلب.'**
  String get urgentResponseWithdrawnHint;

  /// No description provided for @plansTitle.
  ///
  /// In ar, this message translates to:
  /// **'باقاتي'**
  String get plansTitle;

  /// No description provided for @plansSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع باقاتك واختر ما يناسب استخدامك.'**
  String get plansSubtitle;

  /// No description provided for @plansCurrentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الباقات النشطة'**
  String get plansCurrentTitle;

  /// No description provided for @plansAvailableTitle.
  ///
  /// In ar, this message translates to:
  /// **'باقات متاحة لك'**
  String get plansAvailableTitle;

  /// No description provided for @plansNoActive.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقة مدفوعة نشطة. ما زالت الحصة المجانية الأساسية متاحة حسب دورك.'**
  String get plansNoActive;

  /// No description provided for @plansNoAvailable.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد باقات إضافية متاحة لهذا الحساب حاليًا.'**
  String get plansNoAvailable;

  /// No description provided for @plansViewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الباقات والترقية'**
  String get plansViewAll;

  /// No description provided for @plansUpgrade.
  ///
  /// In ar, this message translates to:
  /// **'ترقية الباقة'**
  String get plansUpgrade;

  /// No description provided for @plansSubscribe.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الباقة'**
  String get plansSubscribe;

  /// No description provided for @plansActiveCount.
  ///
  /// In ar, this message translates to:
  /// **'لديك {count} باقة نشطة'**
  String plansActiveCount(int count);

  /// No description provided for @planUsageTitle.
  ///
  /// In ar, this message translates to:
  /// **'استهلاك باقتي'**
  String get planUsageTitle;

  /// No description provided for @planUsageTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الاستهلاك: {used} من {total}'**
  String planUsageTotal(int used, int total);

  /// No description provided for @planApplicationsUsage.
  ///
  /// In ar, this message translates to:
  /// **'تقديمات الوظائف: تم استخدام {used} من {total}'**
  String planApplicationsUsage(int used, int total);

  /// No description provided for @planUrgentUsage.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات العاجلة: تم استخدام {used} من {total}'**
  String planUrgentUsage(int used, int total);

  /// No description provided for @planProposalsUsage.
  ///
  /// In ar, this message translates to:
  /// **'عروض الاستشارات: تم استخدام {used} من {total}'**
  String planProposalsUsage(int used, int total);

  /// No description provided for @planEndsOn.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي في {date}'**
  String planEndsOn(String date);

  /// No description provided for @planDurationDays.
  ///
  /// In ar, this message translates to:
  /// **'صالحة لمدة {count} يومًا'**
  String planDurationDays(int count);

  /// No description provided for @planPrice.
  ///
  /// In ar, this message translates to:
  /// **'{price} جنيه'**
  String planPrice(String price);

  /// No description provided for @planApplicationsFeature.
  ///
  /// In ar, this message translates to:
  /// **'{count} تقديمًا على الوظائف'**
  String planApplicationsFeature(int count);

  /// No description provided for @planUrgentFeature.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلب تغطية عاجلة'**
  String planUrgentFeature(int count);

  /// No description provided for @planProposalsFeature.
  ///
  /// In ar, this message translates to:
  /// **'{count} عرض استشارة'**
  String planProposalsFeature(int count);

  /// No description provided for @planConsultationsFeature.
  ///
  /// In ar, this message translates to:
  /// **'{count} استشارة مهنية'**
  String planConsultationsFeature(int count);

  /// No description provided for @planConsultationsUsage.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات المهنية: {used} من {limit}'**
  String planConsultationsUsage(int used, int limit);

  /// No description provided for @planRemainingApplications.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {remaining} من {total} تقديم'**
  String planRemainingApplications(int remaining, int total);

  /// No description provided for @planRemainingUrgent.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {remaining} من {total} طلب عاجل'**
  String planRemainingUrgent(int remaining, int total);

  /// No description provided for @planRemainingProposals.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {remaining} من {total} عرض'**
  String planRemainingProposals(int remaining, int total);

  /// No description provided for @planPaymentSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الدفع وتفعيل الباقة بنجاح.'**
  String get planPaymentSuccess;

  /// No description provided for @planPaymentPending.
  ///
  /// In ar, this message translates to:
  /// **'الدفع قيد التأكيد. ستظهر الباقة فور اكتمال التأكيد.'**
  String get planPaymentPending;

  /// No description provided for @planPaymentFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إتمام دفع الباقة. حاول مرة أخرى.'**
  String get planPaymentFailed;

  /// No description provided for @plansLoadError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الباقات. تحقق من الاتصال وحاول مرة أخرى.'**
  String get plansLoadError;

  /// No description provided for @applicationsQuotaAction.
  ///
  /// In ar, this message translates to:
  /// **'إدارة باقتي'**
  String get applicationsQuotaAction;

  /// No description provided for @jobLocationSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكان الوظيفة'**
  String get jobLocationSectionTitle;

  /// No description provided for @jobGovernorateFromPharmacy.
  ///
  /// In ar, this message translates to:
  /// **'يتم تحديد المحافظة من بيانات الصيدلية المختارة والموثقة.'**
  String get jobGovernorateFromPharmacy;

  /// No description provided for @jobCenterLabel.
  ///
  /// In ar, this message translates to:
  /// **'المركز أو المدينة'**
  String get jobCenterLabel;

  /// No description provided for @jobAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة'**
  String get jobAreaLabel;

  /// No description provided for @locationOtherCenterOption.
  ///
  /// In ar, this message translates to:
  /// **'مركز أو مدينة أخرى...'**
  String get locationOtherCenterOption;

  /// No description provided for @locationOtherAreaOption.
  ///
  /// In ar, this message translates to:
  /// **'منطقة أخرى...'**
  String get locationOtherAreaOption;

  /// No description provided for @locationCustomCenterLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المركز أو المدينة'**
  String get locationCustomCenterLabel;

  /// No description provided for @locationCustomCenterHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المركز أو المدينة غير الموجودة'**
  String get locationCustomCenterHint;

  /// No description provided for @locationCustomAreaLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنطقة'**
  String get locationCustomAreaLabel;

  /// No description provided for @locationCustomAreaHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المنطقة غير الموجودة'**
  String get locationCustomAreaHint;

  /// No description provided for @jobStreetNeighborhoodLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشارع أو الحي'**
  String get jobStreetNeighborhoodLabel;

  /// No description provided for @jobStreetNeighborhoodHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: شارع الطيران أو الحي السابع'**
  String get jobStreetNeighborhoodHint;

  /// No description provided for @jobErrorLocationDetails.
  ///
  /// In ar, this message translates to:
  /// **'اختر المركز والمنطقة ثم اكتب اسم الشارع أو الحي.'**
  String get jobErrorLocationDetails;

  /// No description provided for @jobQuestionsSectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'أسئلة التقديم'**
  String get jobQuestionsSectionTitle;

  /// No description provided for @jobQuestionsHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية. يجب على المتقدم الإجابة عن كل سؤال تضيفه.'**
  String get jobQuestionsHelper;

  /// No description provided for @jobQuestionScheduledMaterials.
  ///
  /// In ar, this message translates to:
  /// **'هل توافق على العمل في صيدلية بها أدوية مجدولة؟'**
  String get jobQuestionScheduledMaterials;

  /// No description provided for @jobQuestionWorkUnderPressure.
  ///
  /// In ar, this message translates to:
  /// **'هل تستطيع العمل تحت ضغط؟'**
  String get jobQuestionWorkUnderPressure;

  /// No description provided for @jobQuestionStartAvailability.
  ///
  /// In ar, this message translates to:
  /// **'ما المدة المتاحة لبدء العمل؟'**
  String get jobQuestionStartAvailability;

  /// No description provided for @jobQuestionAddAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سؤال'**
  String get jobQuestionAddAction;

  /// No description provided for @jobQuestionAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'سؤال تقديم جديد'**
  String get jobQuestionAddTitle;

  /// No description provided for @jobQuestionLabel.
  ///
  /// In ar, this message translates to:
  /// **'السؤال'**
  String get jobQuestionLabel;

  /// No description provided for @jobQuestionRemoveAction.
  ///
  /// In ar, this message translates to:
  /// **'حذف السؤال'**
  String get jobQuestionRemoveAction;

  /// No description provided for @applicationsQuestionsRequired.
  ///
  /// In ar, this message translates to:
  /// **'أجب عن أسئلة صاحب الوظيفة'**
  String get applicationsQuestionsRequired;

  /// No description provided for @applicationsAnswersRequired.
  ///
  /// In ar, this message translates to:
  /// **'يجب الإجابة عن كل الأسئلة قبل التقديم.'**
  String get applicationsAnswersRequired;

  /// No description provided for @applicationsAnswersTitle.
  ///
  /// In ar, this message translates to:
  /// **'إجابات المتقدم'**
  String get applicationsAnswersTitle;

  /// No description provided for @applicationsLatestTitle.
  ///
  /// In ar, this message translates to:
  /// **'أحدث التقديمات'**
  String get applicationsLatestTitle;

  /// No description provided for @applicationsLatestHelper.
  ///
  /// In ar, this message translates to:
  /// **'آخر المتقدمين على الوظائف التي نشرتها.'**
  String get applicationsLatestHelper;

  /// No description provided for @applicationsSortNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get applicationsSortNewest;

  /// No description provided for @applicationsSortOldest.
  ///
  /// In ar, this message translates to:
  /// **'الأقدم'**
  String get applicationsSortOldest;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicyTitle;

  /// No description provided for @privacyPolicySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'اطّلع على طريقة حماية بياناتك داخل التطبيق'**
  String get privacyPolicySubtitle;

  /// No description provided for @legalErrorAlreadyReviewed.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال تقييمك لهذه الاستشارة مسبقًا.'**
  String get legalErrorAlreadyReviewed;

  /// No description provided for @legalErrorReviewNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'يمكن التقييم بعد إكمال الاستشارة فقط.'**
  String get legalErrorReviewNotAllowed;

  /// No description provided for @adminLegalTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات القانونية'**
  String get adminLegalTitle;

  /// No description provided for @adminLegalRequesterTitle.
  ///
  /// In ar, this message translates to:
  /// **'بيانات طالب الاستشارة'**
  String get adminLegalRequesterTitle;

  /// No description provided for @adminLegalAcceptAction.
  ///
  /// In ar, this message translates to:
  /// **'قبول الاستشارة'**
  String get adminLegalAcceptAction;

  /// No description provided for @adminLegalCompleteAction.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء الاستشارة'**
  String get adminLegalCompleteAction;

  /// No description provided for @adminLegalCompleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تم التواصل مع طالب الاستشارة وإنهاء الاستشارة؟ سيتم إرسال إشعار تقييم له.'**
  String get adminLegalCompleteConfirm;

  /// No description provided for @adminLegalAcceptedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم قبول الاستشارة.'**
  String get adminLegalAcceptedSuccess;

  /// No description provided for @adminLegalCompletedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إنهاء الاستشارة وإرسال طلب التقييم.'**
  String get adminLegalCompletedSuccess;

  /// No description provided for @adminLegalEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد استشارات'**
  String get adminLegalEmptyTitle;

  /// No description provided for @adminLegalEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'ستظهر طلبات الاستشارات المنشورة هنا.'**
  String get adminLegalEmptyBody;

  /// No description provided for @adminLegalStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'مقبولة'**
  String get adminLegalStatusAccepted;

  /// No description provided for @adminLegalRatingTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقييم طالب الاستشارة'**
  String get adminLegalRatingTitle;

  /// No description provided for @legalOwnerFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get legalOwnerFilterAll;

  /// No description provided for @legalOwnerReviewSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال تقييمك بنجاح.'**
  String get legalOwnerReviewSubmitted;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
