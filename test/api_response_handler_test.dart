import 'package:flutter_test/flutter_test.dart';
import 'package:limbo_ui_flutter/limbo_ui_flutter.dart';

void main() {
  test('list responses keep the pagination meta', () {
    final result = ApiResponseHandler.handle({
      'data': [1, 2],
      'meta': {'current_page': 1, 'last_page': 3},
      'links': {},
    }, 200);

    expect(result, {
      'data': [1, 2],
      'meta': {'current_page': 1, 'last_page': 3},
    });
  });

  test('list responses without meta stay as before', () {
    expect(ApiResponseHandler.handle({'data': [1]}, 200), {
      'data': [1],
    });
  });
}
