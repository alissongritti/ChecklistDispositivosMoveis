// lib/core/utils/datas.dart
// Funções puras de data (sem Flutter), fáceis de testar.

DateTime somenteData(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime hojeSemHora() => somenteData(DateTime.now());

bool mesmoDia(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Soma dias de calendário (seguro contra horário de verão, ao contrário de
/// somar uma `Duration`).
DateTime adicionarDias(DateTime d, int dias) =>
    DateTime(d.year, d.month, d.day + dias);

/// Quantidade de dias entre duas datas (b - a), contando por calendário.
int diasEntre(DateTime a, DateTime b) => DateTime.utc(
  b.year,
  b.month,
  b.day,
).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// 'YYYY-MM-DD': formato usado nas consultas SQLite.
String chaveDia(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
