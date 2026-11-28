import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/features/servicos/domain/calculadora_financeira.dart';
import 'package:lucro_certo/features/servicos/models/periodo.dart';
import 'package:lucro_certo/features/servicos/models/servico.dart';

Servico _s(
  String titulo, {
  String categoria = 'profissional',
  double cobrado = 0,
  double gasto = 0,
  double horas = 0,
  bool feito = true,
  bool pago = true,
  DateTime? data,
}) {
  return Servico(
    titulo: titulo,
    categoria: categoria,
    valorCobrado: cobrado,
    valorGasto: gasto,
    horasTrabalhadas: horas,
    dataAgendamento: data ?? DateTime(2026, 8, 10),
    statusConclusao: feito,
    statusPagamento: pago,
  );
}

void main() {
  test('Deve calcular o resumo financeiro e de produtividade corretamente', () {
    final lista = [
      Servico(
        titulo: 'Tarefa 1',
        categoria: 'profissional',
        valorCobrado: 150.0,
        valorGasto: 50.0,
        dataAgendamento: DateTime.now(),
        statusConclusao: true,
        statusPagamento: true,
      ),
      Servico(
        titulo: 'Tarefa 2',
        categoria: 'estudos',
        valorCobrado: 100.0,
        valorGasto: 0.0,
        dataAgendamento: DateTime.now(),
        statusConclusao: false,
        statusPagamento: false,
      ),
    ];

    final resumo = CalculadoraFinanceira.calcular(lista);

    expect(resumo.totalTarefas, equals(2));
    expect(resumo.concluidas, equals(1));
    expect(resumo.pendentes, equals(1));
    expect(resumo.caixaRealizado, equals(150.0));
    expect(resumo.valorAReceber, equals(100.0));
    expect(resumo.lucroLiquido, equals(100.0)); // 150 - 50
  });

  group('exemplo da proposta (01 a 20 de agosto)', () {
    // Ganho R$ 5.000, gasto R$ 500, lucro R$ 4.500, 70 horas.
    final lista = [
      _s(
        'Instalação',
        cobrado: 3000,
        gasto: 300,
        horas: 40,
        data: DateTime(2026, 8, 3),
      ),
      _s(
        'Reparo',
        cobrado: 1500,
        gasto: 150,
        horas: 20,
        data: DateTime(2026, 8, 10),
      ),
      _s(
        'Consultoria',
        cobrado: 500,
        gasto: 50,
        horas: 10,
        data: DateTime(2026, 8, 18),
      ),
    ];
    final intervalo = Intervalo(DateTime(2026, 8, 1), DateTime(2026, 8, 20));
    final r = CalculadoraFinanceira.calcular(
      lista,
      intervalo: intervalo,
      hoje: DateTime(2026, 8, 25),
    );

    test('totais', () {
      expect(r.caixaRealizado, equals(5000));
      expect(r.gastosTotais, equals(500));
      expect(r.lucroLiquido, equals(4500));
      expect(r.horasTotais, equals(70));
    });

    test('médias', () {
      expect(r.diasConsiderados, equals(20));
      expect(r.lucroPorDia, closeTo(225, 0.001)); // 4500 / 20
      expect(r.lucroPorHora, closeTo(64.2857, 0.001)); // 4500 / 70
      expect(r.diasComServico, equals(3));
      expect(r.lucroPorDiaTrabalhado, closeTo(1500, 0.001));
      expect(r.ticketMedio, closeTo(1666.6667, 0.001));
      expect(r.retornoSobreGasto, closeTo(9, 0.001));
    });

    test('rankings', () {
      expect(r.maisLucrativo!.servico.titulo, equals('Instalação'));
      expect(r.menosLucrativo!.servico.titulo, equals('Consultoria'));
      // 2700/40 = 67,5 | 1350/20 = 67,5 | 450/10 = 45 -> empate: fica o 1º
      expect(r.melhorPorHora!.lucroPorHora, closeTo(67.5, 0.001));
    });
  });

  group('casos de borda', () {
    test('lista vazia não quebra (sem divisão por zero)', () {
      final r = CalculadoraFinanceira.calcular(const []);
      expect(r.totalTarefas, equals(0));
      expect(r.taxaConclusao, equals(0));
      expect(r.lucroPorDia, isNull);
      expect(r.lucroPorHora, isNull);
      expect(r.ticketMedio, isNull);
      expect(r.retornoSobreGasto, isNull);
      expect(r.maisLucrativo, isNull);
      expect(r.porCategoria, isEmpty);
    });

    test(
      'serviço sem horas fica fora do lucro por hora e do ranking por hora',
      () {
        final r = CalculadoraFinanceira.calcular([
          _s('Sem horas', cobrado: 200, gasto: 20),
        ]);
        expect(r.lucroPorHora, isNull);
        expect(r.melhorPorHora, isNull);
        expect(r.maisLucrativo, isNotNull);
        expect(r.menosLucrativo, isNull); // só existe um serviço
      },
    );

    test('serviço pendente não entra nas horas nem no ranking', () {
      final r = CalculadoraFinanceira.calcular([
        _s('Pendente', cobrado: 500, horas: 5, feito: false, pago: false),
      ]);
      expect(r.horasTotais, equals(0));
      expect(r.maisLucrativo, isNull);
      expect(r.valorAReceber, equals(500));
    });

    test('concluído mas não pago conta como a receber, não como caixa', () {
      final r = CalculadoraFinanceira.calcular([
        _s('Fiado', cobrado: 300, gasto: 100, pago: false),
      ]);
      expect(r.caixaRealizado, equals(0));
      expect(r.valorAReceber, equals(300));
      expect(r.lucroLiquido, equals(-100));
      expect(r.lucroPrevisto, equals(200));
    });

    test('mês em andamento divide pelos dias decorridos, não pelos 30', () {
      final intervalo = Intervalo(
        DateTime(2026, 11, 1),
        DateTime(2026, 11, 30),
      );
      final r = CalculadoraFinanceira.calcular(
        [_s('A', cobrado: 1000, data: DateTime(2026, 11, 5))],
        intervalo: intervalo,
        hoje: DateTime(2026, 11, 10),
      );
      expect(r.diasConsiderados, equals(10));
      expect(r.lucroPorDia, closeTo(100, 0.001));
    });

    test('período totalmente no futuro não tem média diária', () {
      final intervalo = Intervalo(DateTime(2027, 1, 1), DateTime(2027, 1, 31));
      final r = CalculadoraFinanceira.calcular(
        const [],
        intervalo: intervalo,
        hoje: DateTime(2026, 11, 10),
      );
      expect(r.diasConsiderados, equals(0));
      expect(r.lucroPorDia, isNull);
    });
  });

  test('agrupa por categoria ordenando pela maior receita', () {
    final r = CalculadoraFinanceira.calcular([
      _s('A', categoria: 'estudos', cobrado: 50),
      _s('B', categoria: 'Profissional', cobrado: 400, gasto: 100),
      _s('C', categoria: 'profissional', cobrado: 100),
    ]);
    expect(r.porCategoria.length, equals(2));
    expect(r.porCategoria.first.categoria, equals('profissional'));
    expect(r.porCategoria.first.quantidade, equals(2));
    expect(r.porCategoria.first.receita, equals(500));
    expect(r.porCategoria.first.lucro, equals(400));
  });

  group('série do gráfico', () {
    test('período curto agrupa por dia e preenche dias vazios', () {
      final intervalo = Intervalo(DateTime(2026, 8, 3), DateTime(2026, 8, 9));
      final serie = CalculadoraFinanceira.serie([
        _s('A', cobrado: 100, gasto: 10, data: DateTime(2026, 8, 3)),
        _s('B', cobrado: 50, data: DateTime(2026, 8, 3)),
        _s('C', cobrado: 70, pago: false, data: DateTime(2026, 8, 5)),
      ], intervalo);
      expect(serie.length, equals(7));
      expect(serie.first.mensal, isFalse);
      expect(serie[0].recebido, equals(150));
      expect(serie[0].gastos, equals(10));
      expect(serie[0].lucro, equals(140));
      expect(serie[2].recebido, equals(0)); // não pago não entra como recebido
      expect(serie[6].lucro, equals(0));
    });

    test('período longo agrupa por mês', () {
      final intervalo = Intervalo(DateTime(2026, 1, 1), DateTime(2026, 12, 31));
      final serie = CalculadoraFinanceira.serie([
        _s('A', cobrado: 100, data: DateTime(2026, 1, 20)),
        _s('B', cobrado: 200, data: DateTime(2026, 3, 2)),
        _s('C', cobrado: 300, data: DateTime(2026, 3, 30)),
      ], intervalo);
      expect(serie.length, equals(12));
      expect(serie.first.mensal, isTrue);
      expect(serie[0].recebido, equals(100));
      expect(serie[2].recebido, equals(500));
      expect(serie[11].recebido, equals(0));
    });
  });

  test('intervaloDosDados e variação', () {
    expect(CalculadoraFinanceira.intervaloDosDados(const []), isNull);
    final i = CalculadoraFinanceira.intervaloDosDados([
      _s('A', data: DateTime(2026, 3, 9, 14, 30)),
      _s('B', data: DateTime(2026, 1, 2)),
      _s('C', data: DateTime(2026, 6, 20)),
    ])!;
    expect(i.inicio, equals(DateTime(2026, 1, 2)));
    expect(i.fim, equals(DateTime(2026, 6, 20)));

    expect(CalculadoraFinanceira.variacao(150, 100), closeTo(0.5, 1e-9));
    expect(CalculadoraFinanceira.variacao(50, 100), closeTo(-0.5, 1e-9));
    expect(CalculadoraFinanceira.variacao(10, 0), isNull);
    // base negativa: sair de -100 para -50 é uma melhora de +50%
    expect(CalculadoraFinanceira.variacao(-50, -100), closeTo(0.5, 1e-9));
  });
}
