import 'package:fonkhana_data/fonkhana_data.dart';
import 'package:test/test.dart';

void main() {
  test('reads what people type', () {
    for (final (typed, piasters) in [
      ('1000', 100000),
      (' 1,000 ', 100000),
      ('12.5', 1250),
      ('12.05', 1205),
      ('١٢٫٥', 1250),
      ('٩٩٠', 99000),
      ('0', 0),
      ('99999999.99', maxAmount),
    ]) {
      expect(parsePounds(typed), piasters, reason: typed);
    }
    for (final typed in ['', 'abc', '-5', '1.234', '1.', '.', '123456789']) {
      expect(parsePounds(typed), isNull, reason: typed);
    }
  });

  test('writes amounts', () {
    for (final (piasters, text) in [
      (0, '0'),
      (100, '1'),
      (99900, '999'),
      (100000, '1,000'),
      (123456750, '1,234,567.50'),
      (5, '0.05'),
      (-99000, '-990'),
    ]) {
      expect(formatPounds(piasters), text);
    }
  });
}
