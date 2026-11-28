// lib/features/servicos/domain/calculadora_financeira.dart
import 'package:lucro_certo/core/utils/datas.dart';

import '../models/periodo.dart';
import '../models/servico.dart';

/// Um serviço com seus indicadores, usado nos rankings.
class DesempenhoServico {
  final Servico servico;
  const DesempenhoServico(this.servico);

  double get lucro => servico.lucro;
  double? get lucroPorHora => servico.lucroPorHora;
}

/// Totais de uma categoria (profissional, estudos...).
class DesempenhoCategoria {
  final String categoria;
  final int quantidade;
  final double receita;
  final double gastos;
  final double horas;

  const DesempenhoCategoria({
    required this.categoria,
    required this.quantidade,
    required this.receita,
    required this.gastos,
    required this.horas,
  });

  double get lucro => receita - gastos;
}

/// Um ponto do gráfico (um dia ou um mês).
class PontoSerie {
  final DateTime inicio;
  final bool mensal;
  final double recebido;
  final double gastos;

  const PontoSerie({
    required this.inicio,
    required this.mensal,
    required this.recebido,
    required this.gastos,
  });

  double get lucro => recebido - gastos;
}

class ResumoDashboard {
  final int totalTarefas;
  final int concluidas;
  final int pendentes;

  /// Horas de serviços *concluídos*.
  final double horasTotais;

  /// Soma do valor cobrado dos serviços já pagos.
  final double caixaRealizado;

  /// Soma do valor cobrado dos serviços ainda não pagos.
  final double valorAReceber;
  final double gastosTotais;

  /// Caixa realizado - gastos.
  final double lucroLiquido;

  /// Quantidade de serviços com valor cobrado.
  final int servicosComValor;

  /// Dias do período já decorridos (para a média diária).
  final int diasConsiderados;

  /// Dias distintos em que houve serviço concluído com valor.
  final int diasComServico;

  /// Lucro e horas dos serviços concluídos *com horas informadas*
  /// (base do "lucro por hora").
  final double lucroComHoras;

  final DesempenhoServico? maisLucrativo;
  final DesempenhoServico? menosLucrativo;
  final DesempenhoServico? melhorPorHora;
  final List<DesempenhoCategoria> porCategoria;

  ResumoDashboard({
    required this.totalTarefas,
    required this.concluidas,
    required this.pendentes,
    required this.horasTotais,
    required this.caixaRealizado,
    required this.valorAReceber,
    required this.gastosTotais,
    required this.lucroLiquido,
    this.servicosComValor = 0,
    this.diasConsiderados = 0,
    this.diasComServico = 0,
    this.lucroComHoras = 0,
    this.maisLucrativo,
    this.menosLucrativo,
    this.melhorPorHora,
    this.porCategoria = const [],
  });

  double get taxaConclusao =>
      totalTarefas == 0 ? 0 : (concluidas / totalTarefas) * 100;

  /// Tudo que foi cobrado (pago ou não).
  double get receitaTotal => caixaRealizado + valorAReceber;

  /// Lucro se tudo que falta receber for recebido.
  double get lucroPrevisto => receitaTotal - gastosTotais;

  double? get lucroPorDia =>
      diasConsiderados > 0 ? lucroLiquido / diasConsiderados : null;

  double? get lucroPorDiaTrabalhado =>
      diasComServico > 0 ? lucroLiquido / diasComServico : null;

  double? get lucroPorHora =>
      horasTotais > 0 ? lucroComHoras / horasTotais : null;

  double? get ticketMedio =>
      servicosComValor > 0 ? receitaTotal / servicosComValor : null;

  /// Quanto de lucro para cada R$ 1 gasto (ex.: 3,0 = lucro de 3x o gasto).
  double? get retornoSobreGasto =>
      gastosTotais > 0 ? lucroLiquido / gastosTotais : null;
}

class CalculadoraFinanceira {
  const CalculadoraFinanceira._();

  /// Calcula o resumo de [lista].
  ///
  /// [intervalo] (opcional) define o período, usado para a média por dia.
  /// Se for null, o período é do primeiro ao último serviço da lista.
  /// [hoje] existe para facilitar testes.
  static ResumoDashboard calcular(
    List<Servico> lista, {
    Intervalo? intervalo,
    DateTime? hoje,
  }) {
    int concluidas = 0;
    int pendentes = 0;
    double horas = 0.0;
    double caixa = 0.0;
    double aReceber = 0.0;
    double gastos = 0.0;
    double lucroComHoras = 0.0;
    int comValor = 0;
    final diasComServico = <String>{};
    final candidatos = <Servico>[];
    final categorias =
        <String, List<double>>{}; // [qtd, receita, gastos, horas]

    for (final s in lista) {
      if (s.statusConclusao) {
        concluidas++;
        horas += s.horasTrabalhadas;
        if (s.horasTrabalhadas > 0) lucroComHoras += s.lucro;
        if (s.valorCobrado > 0) {
          diasComServico.add(chaveDia(s.dataAgendamento));
          candidatos.add(s);
        }
      } else {
        pendentes++;
      }
      gastos += s.valorGasto;
      if (s.valorCobrado > 0) comValor++;

      if (s.statusPagamento) {
        caixa += s.valorCobrado;
      } else {
        aReceber += s.valorCobrado;
      }

      final c = categorias.putIfAbsent(
        s.categoria.toLowerCase(),
        () => [0, 0, 0, 0],
      );
      c[0] += 1;
      c[1] += s.valorCobrado;
      c[2] += s.valorGasto;
      c[3] += s.statusConclusao ? s.horasTrabalhadas : 0;
    }

    // Rankings: só serviços concluídos e com valor cobrado.
    DesempenhoServico? mais;
    DesempenhoServico? menos;
    DesempenhoServico? porHora;
    if (candidatos.isNotEmpty) {
      var melhor = candidatos.first;
      var pior = candidatos.first;
      for (final s in candidatos) {
        if (s.lucro > melhor.lucro) melhor = s;
        if (s.lucro < pior.lucro) pior = s;
      }
      mais = DesempenhoServico(melhor);
      // Com um único serviço não existe "menos lucrativo".
      if (candidatos.length > 1 && !identical(pior, melhor)) {
        menos = DesempenhoServico(pior);
      }

      Servico? bom;
      for (final s in candidatos) {
        final h = s.lucroPorHora;
        if (h == null) continue;
        if (bom == null || h > bom.lucroPorHora!) bom = s;
      }
      if (bom != null) porHora = DesempenhoServico(bom);
    }

    final listaCategorias =
        categorias.entries
            .map(
              (e) => DesempenhoCategoria(
                categoria: e.key,
                quantidade: e.value[0].toInt(),
                receita: e.value[1],
                gastos: e.value[2],
                horas: e.value[3],
              ),
            )
            .toList()
          ..sort((a, b) => b.receita.compareTo(a.receita));

    return ResumoDashboard(
      totalTarefas: lista.length,
      concluidas: concluidas,
      pendentes: pendentes,
      horasTotais: horas,
      caixaRealizado: caixa,
      valorAReceber: aReceber,
      gastosTotais: gastos,
      lucroLiquido: caixa - gastos,
      servicosComValor: comValor,
      diasConsiderados: _diasDecorridos(lista, intervalo, hoje),
      diasComServico: diasComServico.length,
      lucroComHoras: lucroComHoras,
      maisLucrativo: mais,
      menosLucrativo: menos,
      melhorPorHora: porHora,
      porCategoria: listaCategorias,
    );
  }

  /// Período efetivo dos dados: do primeiro ao último serviço (ou null se
  /// a lista estiver vazia). Usado quando o filtro é "Todo o período".
  static Intervalo? intervaloDosDados(List<Servico> lista) {
    if (lista.isEmpty) return null;
    var menor = somenteData(lista.first.dataAgendamento);
    var maior = menor;
    for (final s in lista) {
      final d = somenteData(s.dataAgendamento);
      if (d.isBefore(menor)) menor = d;
      if (d.isAfter(maior)) maior = d;
    }
    return Intervalo(menor, maior);
  }

  /// Dias do período que já passaram (até hoje). Para um mês em andamento,
  /// divide o lucro pelos dias *decorridos*, e não pelos 30 do mês, senão a
  /// média diária ficaria artificialmente baixa.
  static int _diasDecorridos(
    List<Servico> lista,
    Intervalo? intervalo,
    DateTime? hoje,
  ) {
    final base = intervalo ?? intervaloDosDados(lista);
    if (base == null) return 0;
    final h = somenteData(hoje ?? DateTime.now());
    final fim = base.fim.isAfter(h) ? h : base.fim;
    final n = diasEntre(base.inicio, fim) + 1;
    return n < 0 ? 0 : n;
  }

  /// Série para o gráfico: um ponto por dia (períodos de até 31 dias) ou por
  /// mês (períodos maiores). Segue a mesma regra do resumo: "recebido" é só o
  /// que já foi pago.
  static List<PontoSerie> serie(
    List<Servico> lista,
    Intervalo intervalo, {
    bool? mensal,
  }) {
    final porMes = mensal ?? intervalo.dias > 31;

    final inicios = <DateTime>[];
    if (porMes) {
      var m = DateTime(intervalo.inicio.year, intervalo.inicio.month, 1);
      final ultimo = DateTime(intervalo.fim.year, intervalo.fim.month, 1);
      while (!m.isAfter(ultimo)) {
        inicios.add(m);
        m = DateTime(m.year, m.month + 1, 1);
      }
    } else {
      var d = intervalo.inicio;
      while (!d.isAfter(intervalo.fim)) {
        inicios.add(d);
        d = adicionarDias(d, 1);
      }
    }

    final recebido = List<double>.filled(inicios.length, 0);
    final gastos = List<double>.filled(inicios.length, 0);

    for (final s in lista) {
      final d = somenteData(s.dataAgendamento);
      if (!intervalo.contem(d)) continue;
      final idx = porMes
          ? (d.year - intervalo.inicio.year) * 12 +
                (d.month - intervalo.inicio.month)
          : diasEntre(intervalo.inicio, d);
      if (idx < 0 || idx >= inicios.length) continue;
      if (s.statusPagamento) recebido[idx] += s.valorCobrado;
      gastos[idx] += s.valorGasto;
    }

    return [
      for (var i = 0; i < inicios.length; i++)
        PontoSerie(
          inicio: inicios[i],
          mensal: porMes,
          recebido: recebido[i],
          gastos: gastos[i],
        ),
    ];
  }

  /// Variação percentual de [atual] em relação a [anterior], como fração
  /// (0,12 = +12%). Null quando o período anterior foi zero (não há base).
  static double? variacao(double atual, double anterior) {
    if (anterior == 0) return null;
    return (atual - anterior) / anterior.abs();
  }
}
