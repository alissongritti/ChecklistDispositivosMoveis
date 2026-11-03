import 'package:flutter/material.dart';
import '../../data/banco_servicos.dart';
import '../../models/servico.dart';

class TelaArquivados extends StatefulWidget {
  const TelaArquivados({super.key});

  @override
  State<TelaArquivados> createState() => _TelaArquivadosState();
}

class _TelaArquivadosState extends State<TelaArquivados> {
  List<Servico> _arquivados = [];
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarArquivados();
  }

  Future<void> _carregarArquivados() async {
    setState(() => _carregando = true);
    final lista = await BancoServicos.listarArquivados();
    if (!mounted) return;
    setState(() {
      _arquivados = lista;
      _carregando = false;
    });
  }

  Future<void> _desarquivar(Servico servico) async {
    await BancoServicos.alternarArquivado(servico.id!, false);
    _carregarArquivados();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${servico.titulo}" foi restaurado para a agenda.'),
      ),
    );
  }

  Future<void> _excluirDefinitivo(Servico servico) async {
    await BancoServicos.excluir(servico.id!);
    _carregarArquivados();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${servico.titulo}" excluído definitivamente.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Itens Arquivados')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _arquivados.isEmpty
          ? const Center(
              child: Text(
                'Nenhum item arquivado.',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: _arquivados.length,
              itemBuilder: (context, index) {
                final item = _arquivados[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.archive, color: Colors.blueGrey),
                    title: Text(
                      item.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Categoria: ${item.categoria}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.unarchive,
                            color: Colors.green,
                          ),
                          tooltip: 'Desarquivar',
                          onPressed: () => _desarquivar(item),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_forever,
                            color: Colors.red,
                          ),
                          tooltip: 'Excluir Definitivamente',
                          onPressed: () => _excluirDefinitivo(item),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
