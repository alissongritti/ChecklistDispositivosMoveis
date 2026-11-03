// lib/features/servicos/models/periodo.dart

enum PeriodoFiltro { semana, mes, personalizado, todos }

/// Intervalo de datas inclusivo (início e fim contam), sempre só com data.
class Intervalo {
  final DateTime inicio;
  final DateTime fim;

  const Intervalo(this.inicio, this.fim);

  /// Semana = segunda a domingo da semana de [hoje].
  /// Mês = do dia 1 ao último dia do mês de [hoje].
  /// Personalizado / Todos = null (calculado dinamicamente ou sem filtro).
  static Intervalo? doPeriodo(PeriodoFiltro periodo, {DateTime? hoje}) {
    final h = hoje ?? DateTime.now();
    final dia = DateTime(h.year, h.month, h.day);

    switch (periodo) {
      case PeriodoFiltro.semana:
        // DateTime normaliza dias fora do intervalo (ex.: dia 0 = último do mês anterior)
        final segunda = DateTime(
          dia.year,
          dia.month,
          dia.day - (dia.weekday - 1),
        );
        return Intervalo(
          segunda,
          DateTime(segunda.year, segunda.month, segunda.day + 6),
        );
      case PeriodoFiltro.mes:
        return Intervalo(
          DateTime(dia.year, dia.month, 1),
          DateTime(dia.year, dia.month + 1, 0),
        );
      case PeriodoFiltro.personalizado:
      case PeriodoFiltro.todos:
        return null;
    }
  }

  bool contem(DateTime data) {
    final d = DateTime(data.year, data.month, data.day);
    return !d.isBefore(inicio) && !d.isAfter(fim);
  }

  /// YYYY-MM-DD, o mesmo formato gravado no SQLite.
  String get inicioIso => _iso(inicio);
  String get fimIso => _iso(fim);

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
