import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/core/utils/datas.dart';
import 'package:lucro_certo/core/utils/numeros.dart';

void main() {
  group('parseDecimal', () {
    test('vírgula decimal (o caso que o app antigo quebrava)', () {
      expect(parseDecimal('12,50'), equals(12.5));
      expect(parseDecimal('0,99'), equals(0.99));
      expect(parseDecimal('150'), equals(150));
    });

    test('ponto decimal e milhar', () {
      expect(parseDecimal('12.5'), equals(12.5));
      expect(parseDecimal('1.234,56'), equals(1234.56));
      expect(parseDecimal('1,234.56'), equals(1234.56));
      expect(parseDecimal('1.234.567'), equals(1234567));
    });

    test('ignora símbolo e espaços', () {
      expect(parseDecimal('R\$ 1.500,00'), equals(1500));
      expect(parseDecimal('  7,5  '), equals(7.5));
    });

    test('vazio e inválido', () {
      expect(parseDecimal(null), isNull);
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('abc'), isNull);
      expect(parseDecimal('1,2,3'), isNull);
    });

    test('digitação em andamento', () {
      expect(parseDecimal('5,'), equals(5));
      expect(parseDecimal(',5'), equals(0.5));
    });
  });

  test('numeroParaCampo usa vírgula e omite zeros', () {
    expect(numeroParaCampo(0), equals(''));
    expect(numeroParaCampo(150), equals('150'));
    expect(numeroParaCampo(1.5), equals('1,5'));
    expect(numeroParaCampo(1234.56), equals('1234,56'));
  });

  group('datas', () {
    test('diasEntre conta por calendário', () {
      expect(
        diasEntre(DateTime(2026, 3, 1), DateTime(2026, 3, 31)),
        equals(30),
      );
      expect(
        diasEntre(DateTime(2026, 3, 31), DateTime(2026, 3, 1)),
        equals(-30),
      );
      // Atravessa a virada de horário de verão sem perder/ganhar dia.
      expect(
        diasEntre(DateTime(2026, 10, 1), DateTime(2026, 11, 1)),
        equals(31),
      );
    });

    test('adicionarDias normaliza mês e ano', () {
      expect(
        adicionarDias(DateTime(2026, 12, 31), 1),
        equals(DateTime(2027, 1, 1)),
      );
      expect(
        adicionarDias(DateTime(2026, 3, 1), -1),
        equals(DateTime(2026, 2, 28)),
      );
    });

    test('chaveDia', () {
      expect(chaveDia(DateTime(2026, 3, 5, 23, 59)), equals('2026-03-05'));
    });
  });
}
