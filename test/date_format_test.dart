import 'package:flutter_test/flutter_test.dart';
import 'package:saas_app/utils/date_format.dart';

void main() {
  test('formats dates as dd/MM/yyyy with zero padding', () {
    expect(formatDate(DateTime(2026, 9, 1)), '01/09/2026');
    expect(formatDate(DateTime(2026, 12, 25)), '25/12/2026');
  });
}
