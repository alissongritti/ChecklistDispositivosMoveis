import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/features/servicos/domain/calculadora_financeira.dart';
import 'package:lucro_certo/features/servicos/models/servico.dart';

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
}
