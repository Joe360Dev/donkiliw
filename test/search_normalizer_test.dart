import 'package:donkiliw/utils/search_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('folds case and look-alike letters', () {
    expect(normalizeForSearch('KIRICƐNNA  Faralo'), 'kiricɛnna faralo');
    expect(normalizeForSearch('Bε tε'), 'bɛ tɛ');
    expect(normalizeForSearch('Ɲuso ŊƆ'), 'ɲuso ŋɔ');
    expect(normalizeForSearch('kɔɔn’ yato'), "kɔɔn' yato");
    expect(normalizeForSearch('Prière'), 'priere');
  });
}
