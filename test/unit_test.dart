import 'package:apna_dukaan_app/core/network/api_exception.dart';
import 'package:apna_dukaan_app/features/shops/domain/shop.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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
      hours: 'Mon–Sat',
    );
    expect(edited.diff(original), {'name': 'B', 'hours': 'Mon–Sat'});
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
