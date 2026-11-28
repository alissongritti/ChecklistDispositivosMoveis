import 'package:flutter/material.dart';

import '../data/banco_servicos.dart';
import '../models/servico.dart';
import 'screens/tela_cadastro.dart';
import 'widgets/fechar_servico_sheet.dart';

/// Ações sobre um serviço compartilhadas entre Agenda, Tarefas e Arquivados,
/// para que se comportem igual em todo lugar.
class AcoesServico {
  const AcoesServico._();

  /// Categorias em que, normalmente, não há dinheiro envolvido: concluir
  /// direto, sem abrir o painel de valores (a menos que a tarefa já tenha
  /// valores cadastrados).
  static bool _pedeValores(Servico s) {
    final cat = s.categoria.toLowerCase();
    return s.temValores || cat == 'profissional' || cat == 'geral';
  }

  /// Marca/desmarca a conclusão. Ao concluir uma tarefa "de trabalho", abre o
  /// painel para registrar recebido, gastos e horas.
  /// Devolve false se o usuário desistiu.
  static Future<bool> alternarConclusao(
    BuildContext context,
    Servico servico,
  ) async {
    if (servico.statusConclusao) {
      await BancoServicos.atualizar(servico.copyWith(statusConclusao: false));
      return true;
    }
    if (!_pedeValores(servico)) {
      await BancoServicos.atualizar(servico.copyWith(statusConclusao: true));
      return true;
    }
    final fechado = await FecharServicoSheet.mostrar(context, servico);
    if (fechado == null) return false;
    await BancoServicos.atualizar(fechado);
    return true;
  }

  static Future<void> alternarPagamento(Servico servico) async {
    final pago = !servico.statusPagamento;
    await BancoServicos.atualizar(
      servico.copyWith(
        statusPagamento: pago,
        dataPagamento: pago ? DateTime.now() : null,
        limparDataPagamento: !pago,
      ),
    );
  }

  static Future<void> arquivar(BuildContext context, Servico servico) async {
    final messenger = ScaffoldMessenger.of(context);
    await BancoServicos.alternarArquivado(servico.id!, true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${servico.titulo}" foi arquivado.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () =>
                BancoServicos.alternarArquivado(servico.id!, false),
          ),
        ),
      );
  }

  static Future<void> excluir(BuildContext context, Servico servico) async {
    final messenger = ScaffoldMessenger.of(context);
    await BancoServicos.excluir(servico.id!);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${servico.titulo}" foi excluído.'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => BancoServicos.inserir(servico),
          ),
        ),
      );
  }

  static Future<void> abrirEdicao(BuildContext context, Servico servico) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaCadastro(servicoParaEdicao: servico),
      ),
    );
  }

  static Future<void> abrirNovo(BuildContext context, {DateTime? data}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TelaCadastro(dataInicial: data)),
    );
  }
}
