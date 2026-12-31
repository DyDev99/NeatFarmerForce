import 'package:flutter_test/flutter_test.dart';

import 'package:nff_farmer_app/core/utilities/formatters.dart';
import 'package:nff_farmer_app/shared/inputs/thousands_formatter.dart';

void main() {
  test('money has a comma after every three digits', () {
    expect(AppFormat.riel(0), '0');
    expect(AppFormat.riel(999), '999');
    expect(AppFormat.riel(120000), '120,000');
    expect(AppFormat.riel(-415000), '−415,000');
    expect(AppFormat.riel(1234567), '1,234,567');
  });

  test('hectares keep the second decimal only when it matters', () {
    expect(AppFormat.hectares(.8), '0.8');
    expect(AppFormat.hectares(.84), '0.84');
    expect(AppFormat.hectares(2), '2.0');
  });

  test('typing money adds the commas and leaves out letters', () {
    const ThousandsFormatter formatter = ThousandsFormatter();
    TextEditingValue type(String text) =>
        formatter.formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

    expect(type('45000').text, '45,000');
    expect(type('45,0001').text, '450,001');
    expect(type('riel').text, '');
    expect(type('123456789012').text, '', reason: 'too long, keeps the old text');
  });
}
