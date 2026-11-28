import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucro_certo/core/constantes.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/tema/tema_controller.dart';

import '../../data/banco_servicos.dart';
import '../../data/pin_service.dart';
import '../../domain/exportacao_csv.dart';
import '../widgets/campo_pin.dart';
import 'tela_arquivados.dart';

class TelaAjustes extends StatefulWidget {
  const TelaAjustes({super.key});

  @override
  State<TelaAjustes> createState() => _TelaAjustesState();
}

class _TelaAjustesState extends State<TelaAjustes> {
  bool _pinAtivo = true;
  bool _pinExiste = false;
  bool _carregado = false;

  @override
  void initState() {
    super.initState();
    _carregarPin();
  }

  Future<void> _carregarPin() async {
    final ativo = await PinService.pinAtivo();
    final existe = await PinService.existePin();
    if (!mounted) return;
    setState(() {
      _pinAtivo = ativo && existe;
      _pinExiste = existe;
      _carregado = true;
    });
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  /// Pede o PIN atual. Devolve true se estiver correto.
  Future<bool> _confirmarPinAtual(String motivo) async {
    final pin = await pedirPin(context, titulo: 'PIN atual', mensagem: motivo);
    if (pin == null || !mounted) return false;
    final r = await PinService.validar(pin);
    if (!mounted) return false;
    if (r.ok) return true;
    if (r.bloqueado) {
      _aviso(
        'Muitas tentativas. Aguarde ${r.bloqueioRestante?.inSeconds ?? 30} s.',
      );
    } else {
      _aviso('PIN incorreto.');
    }
    return false;
  }

  /// Fluxo "novo PIN + confirmação". Devolve o PIN ou null.
  Future<String?> _criarNovoPin() async {
    final primeiro = await pedirPin(
      context,
      titulo: 'Novo PIN',
      mensagem: 'Escolha 4 dígitos.',
    );
    if (primeiro == null || !mounted) return null;
    final segundo = await pedirPin(context, titulo: 'Confirme o PIN');
    if (segundo == null || !mounted) return null;
    if (primeiro != segundo) {
      _aviso('Os PINs não conferem. Nada foi alterado.');
      return null;
    }
    return primeiro;
  }

  Future<void> _alternarPin(bool ligar) async {
    if (ligar) {
      if (!_pinExiste) {
        final novo = await _criarNovoPin();
        if (novo == null) return;
        await PinService.definirPin(novo);
      } else {
        await PinService.definirAtivo(true);
      }
      _aviso('Proteção por PIN ativada.');
    } else {
      if (_pinExiste &&
          !await _confirmarPinAtual(
            'Digite o PIN para desativar a proteção.',
          )) {
        return;
      }
      await PinService.definirAtivo(false);
      _aviso('Proteção por PIN desativada.');
    }
    await _carregarPin();
  }

  Future<void> _alterarPin() async {
    if (!await _confirmarPinAtual('Digite o PIN atual para trocá-lo.')) return;
    final novo = await _criarNovoPin();
    if (novo == null) return;
    await PinService.definirPin(novo);
    _aviso('PIN alterado.');
    await _carregarPin();
  }

  Future<void> _copiarCsv() async {
    final todos = await BancoServicos.listarTodos();
    if (todos.isEmpty) {
      _aviso('Não há dados para exportar.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: exportarServicosCsv(todos)));
    _aviso(
      '${todos.length} registro(s) copiados em CSV. Cole em uma planilha.',
    );
  }

  Future<void> _excluirTudo() async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.warning_amber_rounded, color: ctx.cores.error),
        title: const Text('Apagar todos os dados?'),
        content: const Text(
          'Todas as tarefas, valores e relatórios serão apagados deste aparelho. '
          'Esta ação não pode ser desfeita.',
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
            child: const Text('Apagar tudo'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;
    await BancoServicos.excluirTudo();
    if (mounted) _aviso('Todos os dados foram apagados.');
  }

  Widget _secao(String titulo) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(
      titulo.toUpperCase(),
      style: context.textos.labelMedium?.copyWith(
        color: context.cores.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.8,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListenableBuilder(
        listenable: temaController,
        builder: (context, _) {
          return ListView(
            children: [
              _secao('Aparência'),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Claro'),
                      icon: Icon(Icons.light_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Escuro'),
                      icon: Icon(Icons.dark_mode_outlined),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('Sistema'),
                      icon: Icon(Icons.brightness_auto_outlined),
                    ),
                  ],
                  selected: {temaController.modo},
                  onSelectionChanged: (s) => temaController.definir(s.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Em "Sistema", o app acompanha o modo claro/escuro do celular.',
                  style: context.textos.bodySmall?.copyWith(
                    color: context.cores.onSurfaceVariant,
                  ),
                ),
              ),
              _secao('Segurança'),
              if (!_carregado)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: LinearProgressIndicator(),
                )
              else ...[
                SwitchListTile(
                  secondary: const Icon(Icons.lock_outline),
                  title: const Text('Proteger com PIN'),
                  subtitle: Text(
                    _pinAtivo
                        ? 'O PIN é pedido ao abrir o app'
                        : 'O app abre direto, sem PIN',
                  ),
                  value: _pinAtivo,
                  onChanged: _alternarPin,
                ),
                ListTile(
                  enabled: _pinAtivo,
                  leading: const Icon(Icons.password),
                  title: const Text('Alterar PIN'),
                  onTap: _pinAtivo ? _alterarPin : null,
                ),
              ],
              _secao('Dados'),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('Itens arquivados'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const TelaArquivados(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.file_download_outlined),
                title: const Text('Copiar todos os dados (CSV)'),
                subtitle: const Text('Para colar no Excel ou Planilhas Google'),
                onTap: _copiarCsv,
              ),
              ListTile(
                leading: Icon(
                  Icons.delete_sweep_outlined,
                  color: context.cores.error,
                ),
                title: Text(
                  'Apagar todos os dados',
                  style: TextStyle(color: context.cores.error),
                ),
                onTap: _excluirTudo,
              ),
              _secao('Sobre'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(nomeApp),
                subtitle: const Text(
                  'Versão $versaoApp\nSeus dados ficam somente neste aparelho.',
                ),
                isThreeLine: true,
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
