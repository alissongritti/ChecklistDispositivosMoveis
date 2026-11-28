import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/features/servicos/models/periodo.dart';

void main() {
  // 2026-11-25 é uma quarta-feira.
  final quarta = DateTime(2026, 11, 25, 15, 40);

  test('semana vai de segunda a domingo', () {
    final i = Intervalo.doPeriodo(PeriodoFiltro.semana, hoje: quarta)!;
    expect(i.inicio, equals(DateTime(2026, 11, 23)));
    expect(i.fim, equals(DateTime(2026, 11, 29)));
    expect(i.dias, equals(7));
  });

  test('semana que cruza o mês e o ano', () {
    // 2027-01-01 é sexta: a semana começa em 28/12/2026.
    final i = Intervalo.doPeriodo(
      PeriodoFiltro.semana,
      hoje: DateTime(2027, 1, 1),
    )!;
    expect(i.inicio, equals(DateTime(2026, 12, 28)));
    expect(i.fim, equals(DateTime(2027, 1, 3)));
  });

  test('mês e ano', () {
    final m = Intervalo.doPeriodo(PeriodoFiltro.mes, hoje: quarta)!;
    expect(m.inicio, equals(DateTime(2026, 11, 1)));
    expect(m.fim, equals(DateTime(2026, 11, 30)));
    expect(m.dias, equals(30));

    final fev = Intervalo.doPeriodo(
      PeriodoFiltro.mes,
      hoje: DateTime(2028, 2, 10),
    )!; // bissexto
    expect(fev.fim, equals(DateTime(2028, 2, 29)));

    final a = Intervalo.doPeriodo(PeriodoFiltro.ano, hoje: quarta)!;
    expect(a.inicio, equals(DateTime(2026, 1, 1)));
    expect(a.fim, equals(DateTime(2026, 12, 31)));
    expect(a.dias, equals(365));
  });

  test('hoje, personalizado e todos', () {
    final h = Intervalo.doPeriodo(PeriodoFiltro.hoje, hoje: quarta)!;
    expect(h.inicio, equals(DateTime(2026, 11, 25)));
    expect(h.fim, equals(DateTime(2026, 11, 25)));
    expect(h.dias, equals(1));
    expect(Intervalo.doPeriodo(PeriodoFiltro.personalizado), isNull);
    expect(Intervalo.doPeriodo(PeriodoFiltro.todos), isNull);
  });

  test('contem é inclusivo e ignora o horário', () {
    final i = Intervalo(DateTime(2026, 11, 1), DateTime(2026, 11, 30));
    expect(i.contem(DateTime(2026, 11, 1, 0, 0)), isTrue);
    expect(i.contem(DateTime(2026, 11, 30, 23, 59)), isTrue);
    expect(i.contem(DateTime(2026, 10, 31, 23, 59)), isFalse);
    expect(i.contem(DateTime(2026, 12, 1)), isFalse);
  });

  test('formato ISO usado no SQLite', () {
    final i = Intervalo(DateTime(2026, 3, 5), DateTime(2026, 3, 9));
    expect(i.inicioIso, equals('2026-03-05'));
    expect(i.fimIso, equals('2026-03-09'));
  });

  test('deslocar move a referência por período', () {
    expect(
      Intervalo.deslocar(PeriodoFiltro.semana, quarta, -1),
      equals(DateTime(2026, 11, 18)),
    ); // volta 7 dias (data sem horário)
    expect(
      Intervalo.deslocar(PeriodoFiltro.mes, quarta, 1),
      equals(DateTime(2026, 12, 1)),
    );
    expect(
      Intervalo.deslocar(PeriodoFiltro.mes, DateTime(2026, 1, 31), -1),
      equals(DateTime(2025, 12, 1)),
    );
    expect(
      Intervalo.deslocar(PeriodoFiltro.ano, quarta, -1),
      equals(DateTime(2025, 1, 1)),
    );
    expect(Intervalo.deslocar(PeriodoFiltro.hoje, quarta, 1).day, equals(26));
  });

  test('período anterior de mesmo tamanho', () {
    final i = Intervalo(DateTime(2026, 8, 1), DateTime(2026, 8, 20));
    final a = i.anteriorMesmoTamanho();
    expect(a.fim, equals(DateTime(2026, 7, 31)));
    expect(a.inicio, equals(DateTime(2026, 7, 12)));
    expect(a.dias, equals(i.dias));
  });
}
