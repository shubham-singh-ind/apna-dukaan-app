// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Apna Dukaan';

  @override
  String get tryAgain => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesBody => 'Your changes haven\'t been saved.';

  @override
  String get shopNotFound => 'Shop not found';

  @override
  String get shopNotInAccount => 'This shop isn\'t in your account.';

  @override
  String get goToMyShops => 'Go to my shops';

  @override
  String get account => 'Account';

  @override
  String get delete => 'Delete';

  @override
  String get settings => 'Settings';

  @override
  String get skip => 'Skip';

  @override
  String get today => 'Today';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get chooseLanguageHint => 'You can change it anytime from Account.';

  @override
  String get errorTimeout => 'The server is taking too long. Please try again.';

  @override
  String get errorOffline => 'No internet connection. Check your network and try again.';

  @override
  String get errorCancelled => 'Request cancelled.';

  @override
  String get errorSignInAgain => 'Please sign in again.';

  @override
  String get errorNotFound => 'Not found.';

  @override
  String get errorTooMany => 'Too many attempts. Please wait a few minutes.';

  @override
  String get errorServer => 'Something went wrong on our side. Please try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorOfflineTitle => 'You\'re offline';

  @override
  String get errorLoadTitle => 'Couldn\'t load this';

  @override
  String get srvWrongLogin => 'Wrong username or password.';

  @override
  String get srvWrongCurrentPassword => 'Current password is wrong.';

  @override
  String get srvTooMany => 'Too many attempts. Please wait 15 minutes and try again.';

  @override
  String get srvPasswordShort => 'New password must be at least 8 characters.';

  @override
  String get srvBadCategory => 'Please choose a valid category.';

  @override
  String get srvBadLocality => 'Please choose a valid locality.';

  @override
  String get srvCloseAfterOpen => 'Closing time must be after opening time';

  @override
  String get srvSecondSlot => 'The second slot must start after the first one ends';

  @override
  String get srvPhotoNotFound => 'Photo not found';

  @override
  String get srvImageTooLarge => 'Image too large (max 4MB).';

  @override
  String get srvRequired => 'Required';

  @override
  String get splashTagline => 'Shop owner app';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to manage your shop on Apna Dukaan.';

  @override
  String get loginExpired => 'You were signed out. Please sign in again.';

  @override
  String get username => 'Username';

  @override
  String get usernameRequired => 'Enter your username';

  @override
  String get password => 'Password';

  @override
  String get passwordRequired => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get loginHelp =>
      'Forgot your password or don\'t have an account?\nContact the Apna Dukaan team. We\'ll set it up for you.';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutBody => 'You\'ll need your username and password to sign in again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get myShops => 'My shops';

  @override
  String get changePassword => 'Change password';

  @override
  String get accountHelp =>
      'Need help? Contact the Apna Dukaan team.\nTo change your name or phone, ask the team to update it.';

  @override
  String get passwordChanged => 'Password changed. Other devices have been signed out.';

  @override
  String get currentPassword => 'Current password';

  @override
  String get currentPasswordRequired => 'Enter your current password';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordRule => 'Use at least 8 characters';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordsDontMatch => 'Passwords don\'t match';

  @override
  String get showPasswords => 'Show passwords';

  @override
  String get addShop => 'Add shop';

  @override
  String get noShopsTitle => 'No shops yet';

  @override
  String get noShopsBody => 'Add your shop and the Apna Dukaan team will review it, usually within a day.';

  @override
  String get addYourShop => 'Add your shop';

  @override
  String shopsGreeting(String name) {
    return 'Hi $name, choose a shop to manage.';
  }

  @override
  String get shopsGreetingNoName => 'Hi, choose a shop to manage.';

  @override
  String get switchShop => 'Switch shop';

  @override
  String get addNewShop => 'Add a new shop';

  @override
  String get addAnotherShop => 'Add another shop';

  @override
  String get statusPending => 'Pending review';

  @override
  String get statusRejected => 'Changes needed';

  @override
  String get statusHidden => 'Hidden';

  @override
  String get statusLive => 'Live';

  @override
  String get snackOpen => 'Customers now see your shop as open.';

  @override
  String get snackClosed => 'Customers now see your shop as closed.';

  @override
  String get snackUsualHours => 'Customers now see your usual hours.';

  @override
  String get shopDetails => 'Shop details';

  @override
  String get category => 'Category';

  @override
  String get address => 'Address';

  @override
  String get about => 'About';

  @override
  String get aboutPlaceholder => 'Tell customers what you sell';

  @override
  String get contact => 'Contact';

  @override
  String get phone => 'Phone';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get addPhone => 'Add a phone number';

  @override
  String get addWhatsappNumber => 'Add a WhatsApp number';

  @override
  String get openingHours => 'Opening hours';

  @override
  String hoursNoteOnly(String note) {
    return '$note\nSet day-by-day hours so customers see when you are open.';
  }

  @override
  String get hoursNotSet => 'Not set. Add your hours so customers know when you are open.';

  @override
  String get photos => 'Photos';

  @override
  String get photosEmptyHint => 'Shops with photos get many more visits. Add your shop front and products.';

  @override
  String get mapLocation => 'Map location';

  @override
  String get locationSet => 'Customers can get directions to your shop.';

  @override
  String get locationNotSet => 'Not set yet. Customers use it to find you and get directions.';

  @override
  String get viewOnSite => 'View on Apna Dukaan';

  @override
  String get addCoverPhoto => 'Add a cover photo';

  @override
  String get verifiedTooltip => 'Verified by Apna Dukaan';

  @override
  String get bannerPending =>
      'We\'re reviewing your shop. It will appear on Apna Dukaan once approved. You can keep editing meanwhile.';

  @override
  String bannerRejected(String reason) {
    return 'Changes needed: $reason. Update your shop and it will be sent for review again.';
  }

  @override
  String get rejectedReasonFallback => 'please review your shop details';

  @override
  String get editDetails => 'Edit details';

  @override
  String get bannerHidden =>
      'This shop is hidden from customers. Contact the Apna Dukaan team to make it visible again.';

  @override
  String get bannerLive => 'Your shop is live. Customers nearby can find it on Apna Dukaan.';

  @override
  String get checklistTitle => 'Complete your shop profile';

  @override
  String get checklistSubtitle => 'Complete shops get more customers.';

  @override
  String get checklistPhotos => 'Add at least 3 photos';

  @override
  String get checklistLocation => 'Pin your shop on the map';

  @override
  String get checklistDescription => 'Describe what you sell';

  @override
  String get checklistWhatsapp => 'Add WhatsApp';

  @override
  String get addOpeningHours => 'Add opening hours';

  @override
  String get editOpeningHours => 'Edit opening hours';

  @override
  String get openNowTitleAsk => 'Are you open right now?';

  @override
  String get openNowTitleOpen => 'Your shop is open';

  @override
  String get openNowTitleClosed => 'Your shop is closed';

  @override
  String get openNowHintAsk => 'Tap to tell customers. It resets at midnight.';

  @override
  String get openNowHintSet => 'Until midnight. Tap the other button if that changes.';

  @override
  String get open => 'Open';

  @override
  String get closed => 'Closed';

  @override
  String get customersSee => 'Customers see: ';

  @override
  String get customersSeeNothing =>
      'Customers see no status yet. Add your opening hours so they know when you’re usually open.';

  @override
  String get useUsualHours => 'Use my usual hours';

  @override
  String get statusOpenNow => 'Open now';

  @override
  String get statusClosedNow => 'Closed now';

  @override
  String get statusLikelyOpen => 'Likely open';

  @override
  String get statusLikelyClosed => 'Likely closed';

  @override
  String nextClosesAt(String time) {
    return 'Closes at $time';
  }

  @override
  String get nextOpenTillMidnight => 'Open till midnight';

  @override
  String nextOpensAt(String time) {
    return 'Opens at $time';
  }

  @override
  String nextOpensTomorrowAt(String time) {
    return 'Opens tomorrow at $time';
  }

  @override
  String get nextOpensTomorrow => 'Opens tomorrow';

  @override
  String nextOpensDayAt(String day, String time) {
    return 'Opens $day at $time';
  }

  @override
  String nextOpensDay(String day) {
    return 'Opens $day';
  }

  @override
  String clockTime(String time, String period) {
    String _temp0 = intl.Intl.selectLogic(period, {'lateNight': 'AM', 'morning': 'AM', 'other': 'PM'});
    return '$time $_temp0';
  }

  @override
  String get midnight => 'midnight';

  @override
  String get open24Hours => 'Open 24 hours';

  @override
  String get dayMonday => 'Monday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayFriday => 'Friday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String hoursErrorCloseAfterOpen(String day) {
    return '$day: closing time must be after opening time.';
  }

  @override
  String hoursErrorSecondSlot(String day) {
    return '$day: the second time slot must start after the first one ends.';
  }

  @override
  String get hoursSaved => 'Opening hours saved.';

  @override
  String get hoursRemoved => 'Weekly hours removed.';

  @override
  String get hoursDiscardBody => 'Your opening hours haven\'t been saved.';

  @override
  String get removeWeeklyHours => 'Remove weekly hours';

  @override
  String get saveHours => 'Save hours';

  @override
  String get hoursBannerNew => 'We\'ve filled in common hours. Change them to match your shop, then save.';

  @override
  String get hoursBannerInfo =>
      'Customers see \"Likely open\" or \"Likely closed\" from these hours, unless you tap Open or Closed on your shop page that day.';

  @override
  String get sameAsMonday => 'Same as Monday every day';

  @override
  String get timingNoteLabel => 'Timing note (optional)';

  @override
  String get timingNoteHint => 'e.g. Lunch break 2–3 pm, closed on festivals';

  @override
  String get indiaTimeNote => 'All times are India time.';

  @override
  String get opensAt => 'Opens at';

  @override
  String get closesAt => 'Closes at';

  @override
  String get timeRangeTo => 'to';

  @override
  String get removeBreak => 'Remove break';

  @override
  String get addBreak => 'Add a break';

  @override
  String get addAShop => 'Add a shop';

  @override
  String get shopSavedAddPhotos => 'Shop saved. Now add some photos.';

  @override
  String get savedResubmitted => 'Saved and sent for review again.';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String get phoneInvalid => 'Enter a valid mobile number';

  @override
  String get nextAddPhotos => 'Next: add photos';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get newShopReviewNote => 'New shops are checked by the Apna Dukaan team before customers can see them.';

  @override
  String changesNeededReason(String reason) {
    return 'Changes needed: $reason';
  }

  @override
  String get sectionBasics => 'Basics';

  @override
  String get shopName => 'Shop name';

  @override
  String get shopNameRequired => 'Enter the shop name';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get shopAddress => 'Shop address';

  @override
  String get shopAddressHint => 'Shop no., building, street, landmark';

  @override
  String get addressRequired => 'Enter the address';

  @override
  String get locality => 'Locality';

  @override
  String get chooseLocality => 'Choose a locality';

  @override
  String get sectionAbout => 'About your shop';

  @override
  String get description => 'Description';

  @override
  String get descriptionHint => 'What do you sell? Any specialities, home delivery, brands…';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get whatsappOptional => 'WhatsApp (optional)';

  @override
  String stepOf(int current, int total) {
    return 'STEP $current OF $total';
  }

  @override
  String get stepDetails => 'Details';

  @override
  String get stepLocation => 'Location';

  @override
  String get allSet => 'All set!';

  @override
  String get sentForReview => 'Sent for review';

  @override
  String get submittedLive => 'Your shop is live on Apna Dukaan.';

  @override
  String get submittedPending =>
      'The Apna Dukaan team will check your shop and make it visible to customers. You can keep improving it while you wait.';

  @override
  String get photosAddLater => 'Add later for more visits';

  @override
  String photosAdded(int count) {
    return '$count added';
  }

  @override
  String get pinned => 'Pinned';

  @override
  String get locationAddLater => 'Add later so customers can find you';

  @override
  String get goToMyShop => 'Go to my shop';

  @override
  String get addPhotos => 'Add photos';

  @override
  String photoLimit(int max) {
    return 'You can add up to $max photos. Delete one to add another.';
  }

  @override
  String get photoAccessDenied => 'Allow photo access in your phone settings to add photos.';

  @override
  String get photoOpenFailed => 'Couldn\'t open your photos.';

  @override
  String photosPartlyAdded(int added, int max) {
    return 'Only $added added: the limit is $max photos.';
  }

  @override
  String photoBadType(String name) {
    return '$name isn\'t a JPEG, PNG or WebP image.';
  }

  @override
  String photoTooLarge(String name) {
    return '$name is too large even after resizing.';
  }

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get selectSeveral => 'Select several at once';

  @override
  String get coverUpdated => 'Cover photo updated.';

  @override
  String get deletePhotoTitle => 'Delete this photo?';

  @override
  String get deletePhotoBody => 'It will be removed from your shop page.';

  @override
  String get photoDeleted => 'Photo deleted.';

  @override
  String get view => 'View';

  @override
  String get makeCover => 'Make cover photo';

  @override
  String get makeCoverHint => 'Shown first on your shop page';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get nextMapLocation => 'Next: map location';

  @override
  String get photosIntroEmpty =>
      'Add your shop front, the inside and your best products. Shops with photos get many more visits.';

  @override
  String get photosIntro =>
      'The first photo is your cover. Long-press and drag to reorder, or tap a photo for options.';

  @override
  String photosCount(int count, int max) {
    return '$count of $max photos';
  }

  @override
  String get choosePhotosComputer => 'Choose images from your computer';

  @override
  String get takeOrChoose => 'Take a photo or choose from your gallery';

  @override
  String get cover => 'Cover';

  @override
  String get retry => 'Retry';

  @override
  String get remove => 'Remove';

  @override
  String get add => 'Add';

  @override
  String get pinYourShop => 'Pin your shop';

  @override
  String get locationSaved => 'Location saved.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get moveMapHint => 'Move the map so the pin is on your shop';

  @override
  String get whereIsShop => 'Where is your shop?';

  @override
  String get whereIsShopHint => 'Stand at your shop and use your location, or zoom in and drag the map.';

  @override
  String get findingYou => 'Finding you…';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get saveAndFinish => 'Save and finish';

  @override
  String get saveLocation => 'Save location';

  @override
  String get locOff => 'Location is turned off. Turn it on to find your shop.';

  @override
  String get locDenied => 'Location permission was not given. You can still move the map by hand.';

  @override
  String get locBlockedWeb => 'Location is blocked for this site. Allow it in the browser’s site settings.';

  @override
  String get locBlocked => 'Location permission is blocked. Allow it in the app settings.';

  @override
  String get locFailed => 'Couldn\'t get your location. Try again outdoors, or move the map by hand.';

  @override
  String photosCompressed(String before, String after) {
    return 'Made smaller for faster upload: $before → $after';
  }
}
