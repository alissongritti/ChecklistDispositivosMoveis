// lib/features/servicos/models/periodo.dart
import 'package:lucro_certo/core/utils/datas.dart';

enum PeriodoFiltro { hoje, semana, mes, ano, personalizado, todos }

/// Intervalo de datas inclusivo (início e fim contam), sempre só com data.
class Intervalo {
  final DateTime inicio;
  final DateTime fim;

  const Intervalo(this.inicio, this.fim);

  /// Hoje = o dia de [hoje].
  /// Semana = segunda a domingo da semana de [hoje].
  /// Mês = do dia 1 ao último dia do mês de [hoje].
  /// Ano = 1º de janeiro a 31 de dezembro do ano de [hoje].
  /// Personalizado / Todos = null (calculado dinamicamente ou sem filtro).
  static Intervalo? doPeriodo(PeriodoFiltro periodo, {DateTime? hoje}) {
    final dia = somenteData(hoje ?? DateTime.now());

    switch (periodo) {
      case PeriodoFiltro.hoje:
        return Intervalo(dia, dia);
      case PeriodoFiltro.semana:
        // DateTime normaliza dias fora do intervalo (ex.: dia 0 = último do mês anterior)
        final segunda = adicionarDias(dia, -(dia.weekday - 1));
        return Intervalo(segunda, adicionarDias(segunda, 6));
      case PeriodoFiltro.mes:
        return Intervalo(
          DateTime(dia.year, dia.month, 1),
          DateTime(dia.year, dia.month + 1, 0),
        );
      case PeriodoFiltro.ano:
        return Intervalo(DateTime(dia.year, 1, 1), DateTime(dia.year, 12, 31));
      case PeriodoFiltro.personalizado:
      case PeriodoFiltro.todos:
        return null;
    }
  }

  /// Move a data de referência [passos] períodos (negativo = para trás).
  /// Usado nas setas "anterior / próximo" da tela de relatórios.
  static DateTime deslocar(
    PeriodoFiltro periodo,
    DateTime referencia,
    int passos,
  ) {
    switch (periodo) {
      case PeriodoFiltro.hoje:
        return adicionarDias(referencia, passos);
      case PeriodoFiltro.semana:
        return adicionarDias(referencia, 7 * passos);
      case PeriodoFiltro.mes:
        return DateTime(referencia.year, referencia.month + passos, 1);
      case PeriodoFiltro.ano:
        return DateTime(referencia.year + passos, 1, 1);
      case PeriodoFiltro.personalizado:
      case PeriodoFiltro.todos:
        return referencia;
    }
  }

  bool contem(DateTime data) {
    final d = somenteData(data);
    return !d.isBefore(inicio) && !d.isAfter(fim);
  }

  /// Quantidade de dias do intervalo, contando início e fim.
  int get dias => diasEntre(inicio, fim) + 1;

  /// Intervalo imediatamente anterior, com o mesmo número de dias.
  /// Serve para comparar "este período" com "o período passado".
  Intervalo anteriorMesmoTamanho() {
    final n = dias;
    return Intervalo(adicionarDias(inicio, -n), adicionarDias(inicio, -1));
  }

  /// YYYY-MM-DD, usado nas consultas SQLite (comparadas com os 10 primeiros
  /// caracteres da data gravada).
  String get inicioIso => chaveDia(inicio);
  String get fimIso => chaveDia(fim);
}
