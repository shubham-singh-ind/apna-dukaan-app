import 'package:material_ui/material_ui.dart';

import '../core/location/location_service.dart';
import '../core/network/api_exception.dart';
import '../features/shops/domain/shop.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

/// `context.l10n.signIn` etc. Text lives in lib/l10n/app_en.arb (template) and app_hi.arb.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Text built from data: times, days, open status and errors, in the current language.
extension AppText on AppLocalizations {
  /// Full day name; [i] 0 = Monday.
  String dayName(int i) => [dayMonday, dayTuesday, dayWednesday, dayThursday, dayFriday, daySaturday, daySunday][i];

  String dayShort(int i) => [dayMon, dayTue, dayWed, dayThu, dayFri, daySat, daySun][i];

  String dayNameForKey(String key) => dayName(WeeklyHours.dayKeys.indexOf(key).clamp(0, 6));

  /// "HH:MM" → "9:00 AM" (English) or "सुबह 9:00" (Hindi). "24:00" (an end time) is midnight.
  String time(String hhmm) {
    final m = WeeklyHours.minutes(hhmm);
    if (m == 24 * 60) return midnight;
    final h = m ~/ 60;
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final period = switch (h) {
      < 4 => 'lateNight',
      < 12 => 'morning',
      < 16 => 'afternoon',
      < 19 => 'evening',
      _ => 'night',
    };
    return clockTime('$h12:${(m % 60).toString().padLeft(2, '0')}', period);
  }

  /// "9:00 AM – 1:00 PM, 4:00 PM – 9:00 PM", "Open 24 hours" or "Closed".
  String daySlots(List<TimeSlot> slots) {
    if (slots.isEmpty) return closed;
    if (WeeklyHours.isAllDay(slots)) return open24Hours;
    return slots.map((s) => '${time(s.open)} – ${time(s.close)}').join(', ');
  }

  String hoursProblem(HoursProblem p) =>
      p.secondSlot ? hoursErrorSecondSlot(dayName(p.day)) : hoursErrorCloseAfterOpen(dayName(p.day));

  /// "Open now", "Likely closed", …
  String statusLabel(OpenStatus s) => switch ((s.confirmed, s.isOpen)) {
    (true, true) => statusOpenNow,
    (true, false) => statusClosedNow,
    (false, true) => statusLikelyOpen,
    (false, false) => statusLikelyClosed,
  };

  /// "Closes at 9:00 PM", "Opens tomorrow at 9:00 AM", … Mirrors `describeNext` in the backend's
  /// src/lib/open-status.ts. Falls back to the server's English text from servers without `next`.
  String? statusDetail(OpenStatus s) {
    final n = s.next;
    if (n == null) return s.detail;
    if (!n.opens) return n.time == '24:00' ? nextOpenTillMidnight : nextClosesAt(time(n.time));
    final allDay = n.time == '00:00';
    return switch (n.offset) {
      0 => nextOpensAt(time(n.time)),
      1 => allDay ? nextOpensTomorrow : nextOpensTomorrowAt(time(n.time)),
      _ => allDay ? nextOpensDay(dayNameForKey(n.day)) : nextOpensDayAt(dayNameForKey(n.day), time(n.time)),
    };
  }

  /// "Likely open · Closes at 9:00 PM".
  String statusLine(OpenStatus s) {
    final detail = statusDetail(s);
    return detail == null ? statusLabel(s) : '${statusLabel(s)} · $detail';
  }

  /// Any error, as a sentence for the user.
  String error(Object e) => switch (e) {
    ApiException() => apiError(e),
    LocationFailure() => locationError(e),
    _ => errorGeneric,
  };

  String apiError(ApiException e) => switch (e.kind) {
    ApiErrorKind.timeout => errorTimeout,
    ApiErrorKind.offline => errorOffline,
    ApiErrorKind.cancelled => errorCancelled,
    ApiErrorKind.http when !e.fromServer => switch (e.statusCode) {
      401 => errorSignInAgain,
      404 => errorNotFound,
      429 => errorTooMany,
      final s? when s >= 500 => errorServer,
      _ => errorGeneric,
    },
    ApiErrorKind.http => serverText(e.message),
  };

  /// Known server messages in the current language; anything else is shown as the server sent it.
  String serverText(String message) => switch (message) {
    'Wrong username or password.' => srvWrongLogin,
    'Current password is wrong.' => srvWrongCurrentPassword,
    'Too many attempts. Please wait 15 minutes and try again.' => srvTooMany,
    'New password must be at least 8 characters.' => srvPasswordShort,
    'Please choose a valid category.' => srvBadCategory,
    'Please choose a valid locality.' => srvBadLocality,
    'Closing time must be after opening time' => srvCloseAfterOpen,
    'The second slot must start after the first one ends' => srvSecondSlot,
    'Photo not found' => srvPhotoNotFound,
    'Image too large (max 4MB).' => srvImageTooLarge,
    'Required' => srvRequired,
    'Shop not found' => shopNotFound,
    'Not found' || 'Not found.' => errorNotFound,
    'Please sign in again.' || 'Not signed in.' => errorSignInAgain,
    'Internal server error' => errorServer,
    _ => message,
  };

  String locationError(LocationFailure f) => switch (f.problem) {
    LocationProblem.turnedOff => locOff,
    LocationProblem.denied => locDenied,
    LocationProblem.blockedInBrowser => locBlockedWeb,
    LocationProblem.blocked => locBlocked,
    LocationProblem.failed => locFailed,
  };
}
