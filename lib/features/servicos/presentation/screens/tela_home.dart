import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/banco_servicos.dart';
import '../../models/servico.dart';
import 'tela_cadastro.dart';
import 'tela_dashboard.dart';
import 'tela_arquivados.dart';

class TelaHome extends StatefulWidget {
  const TelaHome({super.key});

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  List<Servico> _servicos = [];
  bool _carregando = true;
  String _categoriaSelecionada = 'Todas';

  final List<String> _categorias = [
    'Todas',
    'Profissional',
    'Estudos',
    'Pessoal',
    'Geral',
  ];

  @override
  void initState() {
    super.initState();
    _carregarServicos();
  }

  Future<void> _carregarServicos() async {
    setState(() => _carregando = true);
    try {
      final lista = await BancoServicos.listarAtivos(
        categoria: _categoriaSelecionada,
      );
      if (!mounted) return;
      setState(() {
        _servicos = lista;
        _carregando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _carregando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao carregar dados: $e')));
    }
  }

  Future<void> _alternarConclusao(Servico servico) async {
    final novoServico = servico.copyWith(
      statusConclusao: !servico.statusConclusao,
    );
    await BancoServicos.atualizar(novoServico);
    _carregarServicos();
  }

  Future<void> _arquivarServico(Servico servico, int index) async {
    await BancoServicos.alternarArquivado(servico.id!, true);
    setState(() {
      _servicos.removeAt(index);
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${servico.titulo}" foi arquivado.'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            await BancoServicos.alternarArquivado(servico.id!, false);
            _carregarServicos();
          },
        ),
      ),
    );
  }

  Future<void> _excluirServico(Servico servico, int index) async {
    await BancoServicos.excluir(servico.id!);
    setState(() {
      _servicos.removeAt(index);
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${servico.titulo}" foi excluído.'),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            await BancoServicos.inserir(servico);
            _carregarServicos();
          },
        ),
      ),
    );
  }

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'profissional':
        return Colors.blue;
      case 'estudos':
        return Colors.purple;
      case 'pessoal':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  IconData _getCategoryIcon(String cat) {
    switch (cat.toLowerCase()) {
      case 'profissional':
        return Icons.work_outline;
      case 'estudos':
        return Icons.school_outlined;
      case 'pessoal':
        return Icons.person_outline;
      default:
        return Icons.task_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('WorkLog & Rotina'),
        actions: [
          IconButton(
            icon: const Icon(Icons.archive_outlined),
            tooltip: 'Ver Arquivados',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TelaArquivados()),
              );
              _carregarServicos();
            },
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Dashboard',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TelaDashboard()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtro por Categoria (FilterChips)
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _categorias.length,
              itemBuilder: (context, i) {
                final cat = _categorias[i];
                final isSelected = _categoriaSelecionada == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(cat),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _categoriaSelecionada = cat;
                        });
                        _carregarServicos();
                      }
                    },
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Lista Principal com Arraste Duplo
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _servicos.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma tarefa encontrada.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _carregarServicos,
                    child: ListView.builder(
                      itemCount: _servicos.length,
                      itemBuilder: (context, index) {
                        final item = _servicos[index];
                        return Dismissible(
                          key: Key('servico_${item.id}'),
                          background: Container(
                            color: Colors.blue,
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 20),
                            child: const Row(
                              children: [
                                Icon(Icons.archive, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Arquivar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          secondaryBackground: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  'Excluir',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.delete, color: Colors.white),
                              ],
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            if (direction == DismissDirection.startToEnd) {
                              // Arrastou Direita -> Arquivar
                              await _arquivarServico(item, index);
                              return false; // Já removemos do estado via controller
                            } else {
                              // Arrastou Esquerda -> Excluir
                              await _excluirServico(item, index);
                              return false;
                            }
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: ListTile(
                              leading: Checkbox(
                                value: item.statusConclusao,
                                onChanged: (_) => _alternarConclusao(item),
                              ),
                              title: Text(
                                item.titulo,
                                style: TextStyle(
                                  decoration: item.statusConclusao
                                      ? TextDecoration.lineThrough
                                      : null,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        _getCategoryIcon(item.categoria),
                                        size: 14,
                                        color: _getCategoryColor(
                                          item.categoria,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        item.categoria.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: _getCategoryColor(
                                            item.categoria,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.calendar_today,
                                        size: 12,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        dateFormat.format(item.dataAgendamento),
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  if (item.cliente != null &&
                                      item.cliente!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2.0),
                                      child: Text(
                                        'Cliente: ${item.cliente}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                              trailing: item.valorCobrado > 0
                                  ? Text(
                                      'R\$ ${item.valorCobrado.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    )
                                  : null,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TelaCadastro(servicoParaEdicao: item),
                                  ),
                                );
                                _carregarServicos();
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TelaCadastro()),
          );
          _carregarServicos();
        },
        icon: const Icon(Icons.add),
        label: const Text('Novo Item'),
      ),
    );
  }
}
