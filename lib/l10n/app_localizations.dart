import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Apna Dukaan'**
  String get appTitle;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @discardChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Your changes haven\'t been saved.'**
  String get discardChangesBody;

  /// No description provided for @shopNotFound.
  ///
  /// In en, this message translates to:
  /// **'Shop not found'**
  String get shopNotFound;

  /// No description provided for @shopNotInAccount.
  ///
  /// In en, this message translates to:
  /// **'This shop isn\'t in your account.'**
  String get shopNotInAccount;

  /// No description provided for @goToMyShops.
  ///
  /// In en, this message translates to:
  /// **'Go to my shops'**
  String get goToMyShops;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @chooseLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'You can change it anytime from Account.'**
  String get chooseLanguageHint;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorOffline;

  /// No description provided for @errorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get errorCancelled;

  /// No description provided for @errorSignInAgain.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorSignInAgain;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found.'**
  String get errorNotFound;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes.'**
  String get errorTooMany;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again.'**
  String get errorServer;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get errorOfflineTitle;

  /// No description provided for @errorLoadTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get errorLoadTitle;

  /// No description provided for @srvWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password.'**
  String get srvWrongLogin;

  /// No description provided for @srvWrongCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password is wrong.'**
  String get srvWrongCurrentPassword;

  /// No description provided for @srvTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait 15 minutes and try again.'**
  String get srvTooMany;

  /// No description provided for @srvPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'New password must be at least 8 characters.'**
  String get srvPasswordShort;

  /// No description provided for @srvBadCategory.
  ///
  /// In en, this message translates to:
  /// **'Please choose a valid category.'**
  String get srvBadCategory;

  /// No description provided for @srvBadLocality.
  ///
  /// In en, this message translates to:
  /// **'Please choose a valid locality.'**
  String get srvBadLocality;

  /// No description provided for @srvCloseAfterOpen.
  ///
  /// In en, this message translates to:
  /// **'Closing time must be after opening time'**
  String get srvCloseAfterOpen;

  /// No description provided for @srvSecondSlot.
  ///
  /// In en, this message translates to:
  /// **'The second slot must start after the first one ends'**
  String get srvSecondSlot;

  /// No description provided for @srvPhotoNotFound.
  ///
  /// In en, this message translates to:
  /// **'Photo not found'**
  String get srvPhotoNotFound;

  /// No description provided for @srvImageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Image too large (max 4MB).'**
  String get srvImageTooLarge;

  /// No description provided for @srvRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get srvRequired;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Shop owner app'**
  String get splashTagline;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your shop on Apna Dukaan.'**
  String get loginSubtitle;

  /// No description provided for @loginExpired.
  ///
  /// In en, this message translates to:
  /// **'You were signed out. Please sign in again.'**
  String get loginExpired;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @usernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameRequired;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordRequired;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password or don\'t have an account?\nContact the Apna Dukaan team. We\'ll set it up for you.'**
  String get loginHelp;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your username and password to sign in again.'**
  String get signOutBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @myShops.
  ///
  /// In en, this message translates to:
  /// **'My shops'**
  String get myShops;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @accountHelp.
  ///
  /// In en, this message translates to:
  /// **'Need help? Contact the Apna Dukaan team.\nTo change your name or phone, ask the team to update it.'**
  String get accountHelp;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Other devices have been signed out.'**
  String get passwordChanged;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @currentPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password'**
  String get currentPasswordRequired;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get newPasswordRule;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmPassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get passwordsDontMatch;

  /// No description provided for @showPasswords.
  ///
  /// In en, this message translates to:
  /// **'Show passwords'**
  String get showPasswords;

  /// No description provided for @addShop.
  ///
  /// In en, this message translates to:
  /// **'Add shop'**
  String get addShop;

  /// No description provided for @noShopsTitle.
  ///
  /// In en, this message translates to:
  /// **'No shops yet'**
  String get noShopsTitle;

  /// No description provided for @noShopsBody.
  ///
  /// In en, this message translates to:
  /// **'Add your shop and the Apna Dukaan team will review it, usually within a day.'**
  String get noShopsBody;

  /// No description provided for @addYourShop.
  ///
  /// In en, this message translates to:
  /// **'Add your shop'**
  String get addYourShop;

  /// No description provided for @shopsGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, choose a shop to manage.'**
  String shopsGreeting(String name);

  /// No description provided for @shopsGreetingNoName.
  ///
  /// In en, this message translates to:
  /// **'Hi, choose a shop to manage.'**
  String get shopsGreetingNoName;

  /// No description provided for @switchShop.
  ///
  /// In en, this message translates to:
  /// **'Switch shop'**
  String get switchShop;

  /// No description provided for @addNewShop.
  ///
  /// In en, this message translates to:
  /// **'Add a new shop'**
  String get addNewShop;

  /// No description provided for @addAnotherShop.
  ///
  /// In en, this message translates to:
  /// **'Add another shop'**
  String get addAnotherShop;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Changes needed'**
  String get statusRejected;

  /// No description provided for @statusHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get statusHidden;

  /// No description provided for @statusLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get statusLive;

  /// No description provided for @snackOpen.
  ///
  /// In en, this message translates to:
  /// **'Customers now see your shop as open.'**
  String get snackOpen;

  /// No description provided for @snackClosed.
  ///
  /// In en, this message translates to:
  /// **'Customers now see your shop as closed.'**
  String get snackClosed;

  /// No description provided for @snackUsualHours.
  ///
  /// In en, this message translates to:
  /// **'Customers now see your usual hours.'**
  String get snackUsualHours;

  /// No description provided for @shopDetails.
  ///
  /// In en, this message translates to:
  /// **'Shop details'**
  String get shopDetails;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tell customers what you sell'**
  String get aboutPlaceholder;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @addPhone.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number'**
  String get addPhone;

  /// No description provided for @addWhatsappNumber.
  ///
  /// In en, this message translates to:
  /// **'Add a WhatsApp number'**
  String get addWhatsappNumber;

  /// No description provided for @openingHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get openingHours;

  /// No description provided for @hoursNoteOnly.
  ///
  /// In en, this message translates to:
  /// **'{note}\nSet day-by-day hours so customers see when you are open.'**
  String hoursNoteOnly(String note);

  /// No description provided for @hoursNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set. Add your hours so customers know when you are open.'**
  String get hoursNotSet;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @photosEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Shops with photos get many more visits. Add your shop front and products.'**
  String get photosEmptyHint;

  /// No description provided for @mapLocation.
  ///
  /// In en, this message translates to:
  /// **'Map location'**
  String get mapLocation;

  /// No description provided for @locationSet.
  ///
  /// In en, this message translates to:
  /// **'Customers can get directions to your shop.'**
  String get locationSet;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet. Customers use it to find you and get directions.'**
  String get locationNotSet;

  /// No description provided for @viewOnSite.
  ///
  /// In en, this message translates to:
  /// **'View on Apna Dukaan'**
  String get viewOnSite;

  /// No description provided for @addCoverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo'**
  String get addCoverPhoto;

  /// No description provided for @verifiedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Verified by Apna Dukaan'**
  String get verifiedTooltip;

  /// No description provided for @bannerPending.
  ///
  /// In en, this message translates to:
  /// **'We\'re reviewing your shop. It will appear on Apna Dukaan once approved. You can keep editing meanwhile.'**
  String get bannerPending;

  /// No description provided for @bannerRejected.
  ///
  /// In en, this message translates to:
  /// **'Changes needed: {reason}. Update your shop and it will be sent for review again.'**
  String bannerRejected(String reason);

  /// No description provided for @rejectedReasonFallback.
  ///
  /// In en, this message translates to:
  /// **'please review your shop details'**
  String get rejectedReasonFallback;

  /// No description provided for @editDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get editDetails;

  /// No description provided for @bannerHidden.
  ///
  /// In en, this message translates to:
  /// **'This shop is hidden from customers. Contact the Apna Dukaan team to make it visible again.'**
  String get bannerHidden;

  /// No description provided for @bannerLive.
  ///
  /// In en, this message translates to:
  /// **'Your shop is live. Customers nearby can find it on Apna Dukaan.'**
  String get bannerLive;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your shop profile'**
  String get checklistTitle;

  /// No description provided for @checklistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Complete shops get more customers.'**
  String get checklistSubtitle;

  /// No description provided for @checklistPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add at least 3 photos'**
  String get checklistPhotos;

  /// No description provided for @checklistLocation.
  ///
  /// In en, this message translates to:
  /// **'Pin your shop on the map'**
  String get checklistLocation;

  /// No description provided for @checklistDescription.
  ///
  /// In en, this message translates to:
  /// **'Describe what you sell'**
  String get checklistDescription;

  /// No description provided for @checklistWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Add WhatsApp'**
  String get checklistWhatsapp;

  /// No description provided for @addOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Add opening hours'**
  String get addOpeningHours;

  /// No description provided for @editOpeningHours.
  ///
  /// In en, this message translates to:
  /// **'Edit opening hours'**
  String get editOpeningHours;

  /// No description provided for @openNowTitleAsk.
  ///
  /// In en, this message translates to:
  /// **'Are you open right now?'**
  String get openNowTitleAsk;

  /// No description provided for @openNowTitleOpen.
  ///
  /// In en, this message translates to:
  /// **'Your shop is open'**
  String get openNowTitleOpen;

  /// No description provided for @openNowTitleClosed.
  ///
  /// In en, this message translates to:
  /// **'Your shop is closed'**
  String get openNowTitleClosed;

  /// No description provided for @openNowHintAsk.
  ///
  /// In en, this message translates to:
  /// **'Tap to tell customers. It resets at midnight.'**
  String get openNowHintAsk;

  /// No description provided for @openNowHintSet.
  ///
  /// In en, this message translates to:
  /// **'Until midnight. Tap the other button if that changes.'**
  String get openNowHintSet;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @customersSee.
  ///
  /// In en, this message translates to:
  /// **'Customers see: '**
  String get customersSee;

  /// No description provided for @customersSeeNothing.
  ///
  /// In en, this message translates to:
  /// **'Customers see no status yet. Add your opening hours so they know when you’re usually open.'**
  String get customersSeeNothing;

  /// No description provided for @useUsualHours.
  ///
  /// In en, this message translates to:
  /// **'Use my usual hours'**
  String get useUsualHours;

  /// No description provided for @statusOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get statusOpenNow;

  /// No description provided for @statusClosedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get statusClosedNow;

  /// No description provided for @statusLikelyOpen.
  ///
  /// In en, this message translates to:
  /// **'Likely open'**
  String get statusLikelyOpen;

  /// No description provided for @statusLikelyClosed.
  ///
  /// In en, this message translates to:
  /// **'Likely closed'**
  String get statusLikelyClosed;

  /// No description provided for @nextClosesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at {time}'**
  String nextClosesAt(String time);

  /// No description provided for @nextOpenTillMidnight.
  ///
  /// In en, this message translates to:
  /// **'Open till midnight'**
  String get nextOpenTillMidnight;

  /// No description provided for @nextOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at {time}'**
  String nextOpensAt(String time);

  /// No description provided for @nextOpensTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow at {time}'**
  String nextOpensTomorrowAt(String time);

  /// No description provided for @nextOpensTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Opens tomorrow'**
  String get nextOpensTomorrow;

  /// No description provided for @nextOpensDayAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {day} at {time}'**
  String nextOpensDayAt(String day, String time);

  /// No description provided for @nextOpensDay.
  ///
  /// In en, this message translates to:
  /// **'Opens {day}'**
  String nextOpensDay(String day);

  /// No description provided for @clockTime.
  ///
  /// In en, this message translates to:
  /// **'{time} {period, select, lateNight{AM} morning{AM} other{PM}}'**
  String clockTime(String time, String period);

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'midnight'**
  String get midnight;

  /// No description provided for @open24Hours.
  ///
  /// In en, this message translates to:
  /// **'Open 24 hours'**
  String get open24Hours;

  /// No description provided for @dayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get dayMonday;

  /// No description provided for @dayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get dayTuesday;

  /// No description provided for @dayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get dayWednesday;

  /// No description provided for @dayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get dayThursday;

  /// No description provided for @dayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get dayFriday;

  /// No description provided for @daySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get daySaturday;

  /// No description provided for @daySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get daySunday;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @hoursErrorCloseAfterOpen.
  ///
  /// In en, this message translates to:
  /// **'{day}: closing time must be after opening time.'**
  String hoursErrorCloseAfterOpen(String day);

  /// No description provided for @hoursErrorSecondSlot.
  ///
  /// In en, this message translates to:
  /// **'{day}: the second time slot must start after the first one ends.'**
  String hoursErrorSecondSlot(String day);

  /// No description provided for @hoursSaved.
  ///
  /// In en, this message translates to:
  /// **'Opening hours saved.'**
  String get hoursSaved;

  /// No description provided for @hoursRemoved.
  ///
  /// In en, this message translates to:
  /// **'Weekly hours removed.'**
  String get hoursRemoved;

  /// No description provided for @hoursDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your opening hours haven\'t been saved.'**
  String get hoursDiscardBody;

  /// No description provided for @removeWeeklyHours.
  ///
  /// In en, this message translates to:
  /// **'Remove weekly hours'**
  String get removeWeeklyHours;

  /// No description provided for @saveHours.
  ///
  /// In en, this message translates to:
  /// **'Save hours'**
  String get saveHours;

  /// No description provided for @hoursBannerNew.
  ///
  /// In en, this message translates to:
  /// **'We\'ve filled in common hours. Change them to match your shop, then save.'**
  String get hoursBannerNew;

  /// No description provided for @hoursBannerInfo.
  ///
  /// In en, this message translates to:
  /// **'Customers see \"Likely open\" or \"Likely closed\" from these hours, unless you tap Open or Closed on your shop page that day.'**
  String get hoursBannerInfo;

  /// No description provided for @sameAsMonday.
  ///
  /// In en, this message translates to:
  /// **'Same as Monday every day'**
  String get sameAsMonday;

  /// No description provided for @timingNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Timing note (optional)'**
  String get timingNoteLabel;

  /// No description provided for @timingNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Lunch break 2–3 pm, closed on festivals'**
  String get timingNoteHint;

  /// No description provided for @indiaTimeNote.
  ///
  /// In en, this message translates to:
  /// **'All times are India time.'**
  String get indiaTimeNote;

  /// No description provided for @opensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at'**
  String get opensAt;

  /// No description provided for @closesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at'**
  String get closesAt;

  /// No description provided for @timeRangeTo.
  ///
  /// In en, this message translates to:
  /// **'to'**
  String get timeRangeTo;

  /// No description provided for @removeBreak.
  ///
  /// In en, this message translates to:
  /// **'Remove break'**
  String get removeBreak;

  /// No description provided for @addBreak.
  ///
  /// In en, this message translates to:
  /// **'Add a break'**
  String get addBreak;

  /// No description provided for @addAShop.
  ///
  /// In en, this message translates to:
  /// **'Add a shop'**
  String get addAShop;

  /// No description provided for @shopSavedAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Shop saved. Now add some photos.'**
  String get shopSavedAddPhotos;

  /// No description provided for @savedResubmitted.
  ///
  /// In en, this message translates to:
  /// **'Saved and sent for review again.'**
  String get savedResubmitted;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number'**
  String get phoneInvalid;

  /// No description provided for @nextAddPhotos.
  ///
  /// In en, this message translates to:
  /// **'Next: add photos'**
  String get nextAddPhotos;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @newShopReviewNote.
  ///
  /// In en, this message translates to:
  /// **'New shops are checked by the Apna Dukaan team before customers can see them.'**
  String get newShopReviewNote;

  /// No description provided for @changesNeededReason.
  ///
  /// In en, this message translates to:
  /// **'Changes needed: {reason}'**
  String changesNeededReason(String reason);

  /// No description provided for @sectionBasics.
  ///
  /// In en, this message translates to:
  /// **'Basics'**
  String get sectionBasics;

  /// No description provided for @shopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get shopName;

  /// No description provided for @shopNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the shop name'**
  String get shopNameRequired;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get chooseCategory;

  /// No description provided for @shopAddress.
  ///
  /// In en, this message translates to:
  /// **'Shop address'**
  String get shopAddress;

  /// No description provided for @shopAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Shop no., building, street, landmark'**
  String get shopAddressHint;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the address'**
  String get addressRequired;

  /// No description provided for @locality.
  ///
  /// In en, this message translates to:
  /// **'Locality'**
  String get locality;

  /// No description provided for @chooseLocality.
  ///
  /// In en, this message translates to:
  /// **'Choose a locality'**
  String get chooseLocality;

  /// No description provided for @sectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About your shop'**
  String get sectionAbout;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What do you sell? Any specialities, home delivery, brands…'**
  String get descriptionHint;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @whatsappOptional.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp (optional)'**
  String get whatsappOptional;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'STEP {current} OF {total}'**
  String stepOf(int current, int total);

  /// No description provided for @stepDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get stepDetails;

  /// No description provided for @stepLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get stepLocation;

  /// No description provided for @allSet.
  ///
  /// In en, this message translates to:
  /// **'All set!'**
  String get allSet;

  /// No description provided for @sentForReview.
  ///
  /// In en, this message translates to:
  /// **'Sent for review'**
  String get sentForReview;

  /// No description provided for @submittedLive.
  ///
  /// In en, this message translates to:
  /// **'Your shop is live on Apna Dukaan.'**
  String get submittedLive;

  /// No description provided for @submittedPending.
  ///
  /// In en, this message translates to:
  /// **'The Apna Dukaan team will check your shop and make it visible to customers. You can keep improving it while you wait.'**
  String get submittedPending;

  /// No description provided for @photosAddLater.
  ///
  /// In en, this message translates to:
  /// **'Add later for more visits'**
  String get photosAddLater;

  /// No description provided for @photosAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String photosAdded(int count);

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @locationAddLater.
  ///
  /// In en, this message translates to:
  /// **'Add later so customers can find you'**
  String get locationAddLater;

  /// No description provided for @goToMyShop.
  ///
  /// In en, this message translates to:
  /// **'Go to my shop'**
  String get goToMyShop;

  /// No description provided for @addPhotos.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// No description provided for @photoLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to {max} photos. Delete one to add another.'**
  String photoLimit(int max);

  /// No description provided for @photoAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Allow photo access in your phone settings to add photos.'**
  String get photoAccessDenied;

  /// No description provided for @photoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open your photos.'**
  String get photoOpenFailed;

  /// No description provided for @photosPartlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Only {added} added: the limit is {max} photos.'**
  String photosPartlyAdded(int added, int max);

  /// No description provided for @photoBadType.
  ///
  /// In en, this message translates to:
  /// **'{name} isn\'t a JPEG, PNG or WebP image.'**
  String photoBadType(String name);

  /// No description provided for @photoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{name} is too large even after resizing.'**
  String photoTooLarge(String name);

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @selectSeveral.
  ///
  /// In en, this message translates to:
  /// **'Select several at once'**
  String get selectSeveral;

  /// No description provided for @coverUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cover photo updated.'**
  String get coverUpdated;

  /// No description provided for @deletePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get deletePhotoTitle;

  /// No description provided for @deletePhotoBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from your shop page.'**
  String get deletePhotoBody;

  /// No description provided for @photoDeleted.
  ///
  /// In en, this message translates to:
  /// **'Photo deleted.'**
  String get photoDeleted;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @makeCover.
  ///
  /// In en, this message translates to:
  /// **'Make cover photo'**
  String get makeCover;

  /// No description provided for @makeCoverHint.
  ///
  /// In en, this message translates to:
  /// **'Shown first on your shop page'**
  String get makeCoverHint;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @nextMapLocation.
  ///
  /// In en, this message translates to:
  /// **'Next: map location'**
  String get nextMapLocation;

  /// No description provided for @photosIntroEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your shop front, the inside and your best products. Shops with photos get many more visits.'**
  String get photosIntroEmpty;

  /// No description provided for @photosIntro.
  ///
  /// In en, this message translates to:
  /// **'The first photo is your cover. Long-press and drag to reorder, or tap a photo for options.'**
  String get photosIntro;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} photos'**
  String photosCount(int count, int max);

  /// No description provided for @choosePhotosComputer.
  ///
  /// In en, this message translates to:
  /// **'Choose images from your computer'**
  String get choosePhotosComputer;

  /// No description provided for @takeOrChoose.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or choose from your gallery'**
  String get takeOrChoose;

  /// No description provided for @cover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get cover;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @pinYourShop.
  ///
  /// In en, this message translates to:
  /// **'Pin your shop'**
  String get pinYourShop;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved.'**
  String get locationSaved;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @moveMapHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map so the pin is on your shop'**
  String get moveMapHint;

  /// No description provided for @whereIsShop.
  ///
  /// In en, this message translates to:
  /// **'Where is your shop?'**
  String get whereIsShop;

  /// No description provided for @whereIsShopHint.
  ///
  /// In en, this message translates to:
  /// **'Stand at your shop and use your location, or zoom in and drag the map.'**
  String get whereIsShopHint;

  /// No description provided for @findingYou.
  ///
  /// In en, this message translates to:
  /// **'Finding you…'**
  String get findingYou;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @saveAndFinish.
  ///
  /// In en, this message translates to:
  /// **'Save and finish'**
  String get saveAndFinish;

  /// No description provided for @saveLocation.
  ///
  /// In en, this message translates to:
  /// **'Save location'**
  String get saveLocation;

  /// No description provided for @locOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn it on to find your shop.'**
  String get locOff;

  /// No description provided for @locDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not given. You can still move the map by hand.'**
  String get locDenied;

  /// No description provided for @locBlockedWeb.
  ///
  /// In en, this message translates to:
  /// **'Location is blocked for this site. Allow it in the browser’s site settings.'**
  String get locBlockedWeb;

  /// No description provided for @locBlocked.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Allow it in the app settings.'**
  String get locBlocked;

  /// No description provided for @locFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again outdoors, or move the map by hand.'**
  String get locFailed;

  /// After picking photos: total size before and after compression, e.g. 8.4 MB → 620 KB
  ///
  /// In en, this message translates to:
  /// **'Made smaller for faster upload: {before} → {after}'**
  String photosCompressed(String before, String after);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
