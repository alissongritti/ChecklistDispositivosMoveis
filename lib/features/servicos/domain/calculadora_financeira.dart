import '../models/servico.dart';

class ResumoDashboard {
  final int totalTarefas;
  final int concluidas;
  final int pendentes;
  final double horasTotais;
  final double caixaRealizado;
  final double valorAReceber;
  final double gastosTotais;
  final double lucroLiquido;

  ResumoDashboard({
    required this.totalTarefas,
    required this.concluidas,
    required this.pendentes,
    required this.horasTotais,
    required this.caixaRealizado,
    required this.valorAReceber,
    required this.gastosTotais,
    required this.lucroLiquido,
  });

  double get taxaConclusao =>
      totalTarefas == 0 ? 0 : (concluidas / totalTarefas) * 100;
}

class CalculadoraFinanceira {
  static ResumoDashboard calcular(List<Servico> lista) {
    int total = lista.length;
    int concluidas = 0;
    int pendentes = 0;
    double horas = 0.0;
    double caixa = 0.0;
    double aReceber = 0.0;
    double gastos = 0.0;

    for (var s in lista) {
      if (s.statusConclusao) {
        concluidas++;
      } else {
        pendentes++;
      }
      horas += s.horasTrabalhadas;
      gastos += s.valorGasto;

      if (s.statusPagamento) {
        caixa += s.valorCobrado;
      } else {
        aReceber += s.valorCobrado;
      }
    }

    double lucro = caixa - gastos;

    return ResumoDashboard(
      totalTarefas: total,
      concluidas: concluidas,
      pendentes: pendentes,
      horasTotais: horas,
      caixaRealizado: caixa,
      valorAReceber: aReceber,
      gastosTotais: gastos,
      lucroLiquido: lucro,
    );
  }
}
