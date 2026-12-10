import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/domain/search/normalise.dart';

void main() {
  group('normaliseForSearch (BR-31)', () {
    test('ignores case and accents', () {
      expect(normaliseForSearch('PIRÃO'), 'pirao');
      expect(normaliseForSearch('pirão'), 'pirao');
      expect(normaliseForSearch('pirao'), 'pirao');
      expect(normaliseForSearch('São Cristóvão'), 'sao cristovao');
      expect(normaliseForSearch('Canindé de São Francisco'), 'caninde de sao francisco');
    });

    test('folds the cedilla and every Portuguese accent', () {
      expect(normaliseForSearch('Paçoca à moda, ê, ô, ü'), 'pacoca a moda, e, o, u');
    });

    test('treats hyphens and apostrophes as spaces and collapses spaces', () {
      expect(normaliseForSearch('Pé-de-moleque'), 'pe de moleque');
      expect(normaliseForSearch("Itaporanga d'Ajuda"), 'itaporanga d ajuda');
      expect(normaliseForSearch('  beiju   molhado  '), 'beiju molhado');
    });

    test('returns an empty string for blank input', () {
      expect(normaliseForSearch(''), '');
      expect(normaliseForSearch('   '), '');
    });
  });
}
