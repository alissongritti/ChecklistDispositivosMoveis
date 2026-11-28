import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

import '../../data/banco_servicos.dart';
import '../../models/servico.dart';
import '../acoes_servico.dart';
import '../categorias.dart';
import '../formatadores.dart';
import '../widgets/estado_vazio.dart';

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
    BancoServicos.alteracoes.addListener(_carregarArquivados);
    _carregarArquivados();
  }

  @override
  void dispose() {
    BancoServicos.alteracoes.removeListener(_carregarArquivados);
    super.dispose();
  }

  Future<void> _carregarArquivados() async {
    final lista = await BancoServicos.listarArquivados();
    if (!mounted) return;
    setState(() {
      _arquivados = lista;
      _carregando = false;
    });
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _desarquivar(Servico servico) async {
    await BancoServicos.alternarArquivado(servico.id!, false);
    if (!mounted) return;
    _aviso('"${servico.titulo}" foi restaurado para a agenda.');
  }

  Future<void> _excluirDefinitivo(Servico servico) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir definitivamente?'),
        content: Text(
          '"${servico.titulo}" será apagado e some dos relatórios.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.cores.error,
              foregroundColor: ctx.cores.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    await BancoServicos.excluir(servico.id!);
    if (!mounted) return;
    _aviso('"${servico.titulo}" excluído definitivamente.');
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Scaffold(
      appBar: AppBar(title: const Text('Itens arquivados')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : _arquivados.isEmpty
          ? const EstadoVazio(
              icone: Icons.archive_outlined,
              titulo: 'Nenhum item arquivado',
              mensagem: 'Arraste uma tarefa para a direita para arquivá-la. Os valores continuam contando nos relatórios.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: _arquivados.length,
              itemBuilder: (context, index) {
                final item = _arquivados[index];
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  color: cores.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: cores.outlineVariant),
                  ),
                  child: ListTile(
                    onTap: () => AcoesServico.abrirEdicao(context, item),
                    leading: Icon(Icons.archive_outlined, color: cores.outline),
                    title: Text(
                      item.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${nomeCategoria(item.categoria)} • ${formatoData.format(item.dataAgendamento)}'
                      '${item.valorCobrado > 0 ? ' • ${formatarMoeda(item.valorCobrado)}' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            Icons.unarchive_outlined,
                            color: context.semantica.sucesso,
                          ),
                          tooltip: 'Desarquivar',
                          onPressed: () => _desarquivar(item),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.delete_forever_outlined,
                            color: cores.error,
                          ),
                          tooltip: 'Excluir definitivamente',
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
