import 'package:apna_dukaan_app/core/network/api_exception.dart';
import 'package:apna_dukaan_app/features/shops/domain/shop.dart';
import 'package:apna_dukaan_app/l10n/l10n.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import 'support/fakes.dart';

void main() {
  test('ShopInput.diff returns only changed fields; blanks become null', () {
    final original = ShopInput.fromShop(shopFixture('s1', 'A'));
    final edited = ShopInput(
      name: 'B',
      categoryId: original.categoryId,
      localityId: original.localityId,
      address: original.address,
      phone: '   ',
      whatsapp: '98765 43210',
    );
    expect(edited.diff(original), {'name': 'B', 'whatsapp': '98765 43210'});
  });

  test('WeeklyHours: JSON round trip, validation and formatting', () {
    final h = WeeklyHours.fromJson({
      'mon': [
        ['09:00', '13:00'],
        ['16:00', '21:00'],
      ],
      'sun': <List<String>>[],
      'sat': [
        ['00:00', '24:00'],
      ],
    })!;
    expect(h.toJson()['mon'], [
      ['09:00', '13:00'],
      ['16:00', '21:00'],
    ]);
    expect(h['tue'], isEmpty);
    expect(h.validate(), isNull);
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.daySlots(h['mon']), '9:00 AM – 1:00 PM, 4:00 PM – 9:00 PM');
    expect(en.daySlots(h['sat']), 'Open 24 hours');
    expect(en.daySlots(h['sun']), 'Closed');
    final problem = h.withDay('mon', [(open: '21:00', close: '09:00')]).validate()!;
    expect(en.hoursProblem(problem), contains('Monday'));
  });

  test('Hindi: times use the part of the day, statuses and server errors are translated', () {
    final hi = lookupAppLocalizations(const Locale('hi'));
    expect(hi.time('09:00'), 'सुबह 9:00');
    expect(hi.time('13:30'), 'दोपहर 1:30');
    expect(hi.time('18:00'), 'शाम 6:00');
    expect(hi.time('21:00'), 'रात 9:00');
    expect(hi.time('24:00'), 'रात 12:00');
    const closedNow = OpenStatus(
      isOpen: false,
      confirmed: true,
      label: 'Closed now',
      next: (opens: true, offset: 1, day: 'tue', time: '09:00'),
    );
    expect(hi.statusLine(closedNow), 'अभी बंद है · कल सुबह 9:00 बजे खुलेगी');
    expect(
      hi.apiError(const ApiException('Wrong username or password.', statusCode: 401)),
      'यूज़रनेम या पासवर्ड गलत है।',
    );
    // Unknown server text is shown as sent.
    expect(hi.apiError(const ApiException('Something new', statusCode: 400)), 'Something new');
  });

  test('Open status detail is built from `next`, like the server', () {
    final en = lookupAppLocalizations(const Locale('en'));
    OpenStatus s(NextChange next) => OpenStatus(isOpen: !next.opens, confirmed: false, label: '', next: next);
    expect(en.statusLine(s((opens: false, offset: 0, day: 'mon', time: '21:00'))), 'Likely open · Closes at 9:00 PM');
    expect(en.statusDetail(s((opens: false, offset: 0, day: 'mon', time: '24:00'))), 'Open till midnight');
    expect(en.statusDetail(s((opens: true, offset: 0, day: 'mon', time: '16:00'))), 'Opens at 4:00 PM');
    expect(en.statusDetail(s((opens: true, offset: 1, day: 'tue', time: '00:00'))), 'Opens tomorrow');
    expect(en.statusDetail(s((opens: true, offset: 3, day: 'thu', time: '10:00'))), 'Opens Thursday at 10:00 AM');
    // An older server without `next` → its English detail.
    expect(
      en.statusDetail(const OpenStatus(isOpen: true, confirmed: false, label: '', detail: 'Closes soon')),
      'Closes soon',
    );
  });

  test('CategoryRef reads the optional icon URL', () {
    final withIcon = CategoryRef.fromJson({
      'id': 'c1',
      'name': 'Grocery',
      'iconUrl': 'https://x/uploads/categories/a.png',
    });
    expect(withIcon.iconUrl, 'https://x/uploads/categories/a.png');
    expect(CategoryRef.fromJson({'id': 'c2', 'name': 'Sweets', 'iconUrl': null}).iconUrl, isNull);
    expect(CategoryRef.fromJson({'id': 'c3', 'name': 'Old server'}).iconUrl, isNull);
  });

  test('ApiException reads the server message and field errors', () {
    final req = RequestOptions(path: '/owner/shops');
    final e = ApiException.fromDio(
      DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: req,
          statusCode: 422,
          data: {
            'error': {
              'message': 'Validation failed',
              'details': {
                'fieldErrors': {
                  'name': ['Required'],
                },
              },
            },
          },
        ),
      ),
    );
    expect(e.statusCode, 422);
    expect(e.fieldErrors, {'name': 'Required'});
    expect(e.message, 'Required');
  });

  test('ApiException maps connection errors to a friendly offline message', () {
    final e = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.isNetwork, isTrue);
    expect(e.message, contains('No internet'));
  });
}
