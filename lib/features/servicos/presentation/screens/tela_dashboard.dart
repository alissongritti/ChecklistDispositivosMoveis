import 'package:flutter/material.dart';

import '../../data/banco_servicos.dart';
import '../../domain/calculadora_financeira.dart';

class TelaDashboard extends StatefulWidget {
  const TelaDashboard({super.key});

  @override
  State<TelaDashboard> createState() => _TelaDashboardState();
}

class _TelaDashboardState extends State<TelaDashboard> {
  ResumoDashboard? _resumo;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDashboard();
  }

  Future<void> _carregarDashboard() async {
    final todos = await BancoServicos.listarTodos();
    final resumo = CalculadoraFinanceira.calcular(todos);
    if (!mounted) return;
    setState(() {
      _resumo = resumo;
      _carregando = false;
    });
  }

  Widget _buildCardMetric({
    required String titulo,
    required String valor,
    required IconData icone,
    required Color cor,
    String? subtitulo,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: cor.withValues(alpha: 0.15),
              child: Icon(icone, color: cor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    valor,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitulo != null)
                    Text(
                      subtitulo,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Híbrido')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📊 Produtividade & Tarefas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'Total Anotadas',
                          valor: '${_resumo!.totalTarefas}',
                          icone: Icons.assignment,
                          cor: Colors.blue,
                        ),
                      ),
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'Taxa Conclusão',
                          valor:
                              '${_resumo!.taxaConclusao.toStringAsFixed(0)}%',
                          icone: Icons.pie_chart,
                          cor: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'Concluídas',
                          valor: '${_resumo!.concluidas}',
                          icone: Icons.check_circle,
                          cor: Colors.green,
                        ),
                      ),
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'Pendentes',
                          valor: '${_resumo!.pendentes}',
                          icone: Icons.pending_actions,
                          cor: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    '💰 Financeiro & Serviços',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildCardMetric(
                    titulo: 'Lucro Líquido Realizado',
                    valor: 'R\$ ${_resumo!.lucroLiquido.toStringAsFixed(2)}',
                    icone: Icons.account_balance_wallet,
                    cor: _resumo!.lucroLiquido >= 0 ? Colors.teal : Colors.red,
                    subtitulo: 'Caixa Realizado - Gastos Totais',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'Caixa Realizado',
                          valor:
                              'R\$ ${_resumo!.caixaRealizado.toStringAsFixed(2)}',
                          icone: Icons.arrow_upward,
                          cor: Colors.green,
                        ),
                      ),
                      Expanded(
                        child: _buildCardMetric(
                          titulo: 'A Receber',
                          valor:
                              'R\$ ${_resumo!.valorAReceber.toStringAsFixed(2)}',
                          icone: Icons.schedule,
                          cor: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildCardMetric(
                    titulo: 'Gastos / Custos Totais',
                    valor: 'R\$ ${_resumo!.gastosTotais.toStringAsFixed(2)}',
                    icone: Icons.arrow_downward,
                    cor: Colors.redAccent,
                  ),
                ],
              ),
            ),
    );
  }
}
