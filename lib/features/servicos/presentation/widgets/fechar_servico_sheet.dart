import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/utils/formatador_decimal.dart';
import 'package:lucro_certo/core/utils/numeros.dart';

import '../../models/servico.dart';
import '../formatadores.dart';

/// Painel que aparece ao marcar um serviço como concluído, para registrar
/// quanto foi recebido/gasto e quantas horas levou. É o coração do app:
/// é aqui que os números dos relatórios nascem.
///
/// Devolve o [Servico] já atualizado (e concluído) ou null se o usuário
/// fechar o painel sem concluir.
class FecharServicoSheet extends StatefulWidget {
  const FecharServicoSheet({super.key, required this.servico});

  final Servico servico;

  static Future<Servico?> mostrar(BuildContext context, Servico servico) {
    return showModalBottomSheet<Servico>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FecharServicoSheet(servico: servico),
    );
  }

  @override
  State<FecharServicoSheet> createState() => _FecharServicoSheetState();
}

class _FecharServicoSheetState extends State<FecharServicoSheet> {
  late final TextEditingController _cobrado;
  late final TextEditingController _gasto;
  late final TextEditingController _horas;
  late bool _pago;

  @override
  void initState() {
    super.initState();
    final s = widget.servico;
    _cobrado = TextEditingController(text: numeroParaCampo(s.valorCobrado));
    _gasto = TextEditingController(text: numeroParaCampo(s.valorGasto));
    _horas = TextEditingController(text: numeroParaCampo(s.horasTrabalhadas));
    _pago = s.statusPagamento;
  }

  @override
  void dispose() {
    _cobrado.dispose();
    _gasto.dispose();
    _horas.dispose();
    super.dispose();
  }

  double get _lucro =>
      (parseDecimal(_cobrado.text) ?? 0) - (parseDecimal(_gasto.text) ?? 0);

  void _concluir({required bool comValores}) {
    final s = widget.servico;
    if (!comValores) {
      Navigator.of(context).pop(s.copyWith(statusConclusao: true));
      return;
    }
    final cobrado = parseDecimal(_cobrado.text) ?? 0;
    final pago = _pago && cobrado > 0;
    Navigator.of(context).pop(
      s.copyWith(
        statusConclusao: true,
        valorCobrado: cobrado,
        valorGasto: parseDecimal(_gasto.text) ?? 0,
        horasTrabalhadas: parseDecimal(_horas.text) ?? 0,
        statusPagamento: pago,
        dataPagamento: pago ? (s.dataPagamento ?? DateTime.now()) : null,
        limparDataPagamento: !pago,
      ),
    );
  }

  InputDecoration _campo(String rotulo, IconData icone) => InputDecoration(
    labelText: rotulo,
    prefixIcon: Icon(icone),
    border: const OutlineInputBorder(),
  );

  @override
  Widget build(BuildContext context) {
    final sem = context.semantica;
    final lucro = _lucro;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Concluir serviço', style: context.textos.titleLarge),
            const SizedBox(height: 2),
            Text(
              widget.servico.titulo,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textos.bodyMedium?.copyWith(
                color: context.cores.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cobrado,
                    autofocus: !widget.servico.temValores,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [FormatadorDecimal()],
                    onChanged: (_) => setState(() {}),
                    decoration: _campo(
                      'Recebido (R\$)',
                      Icons.payments_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _gasto,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [FormatadorDecimal()],
                    onChanged: (_) => setState(() {}),
                    decoration: _campo('Gastos (R\$)', Icons.money_off),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _horas,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [FormatadorDecimal()],
              onChanged: (_) => setState(() {}),
              decoration: _campo('Horas trabalhadas', Icons.timer_outlined),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pagamento já recebido'),
              subtitle: const Text('Desligado = fica em "A receber"'),
              value: _pago,
              onChanged: (v) => setState(() => _pago = v),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (lucro >= 0 ? sem.sucesso : sem.perigo).withValues(
                  alpha: 0.12,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    lucro >= 0 ? Icons.trending_up : Icons.trending_down,
                    color: lucro >= 0 ? sem.sucesso : sem.perigo,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Lucro deste serviço: ${formatarMoeda(lucro)}',
                      style: context.textos.titleSmall?.copyWith(
                        color: lucro >= 0 ? sem.sucesso : sem.perigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => _concluir(comValores: false),
                  child: const Text('Pular valores'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: () => _concluir(comValores: true),
                  icon: const Icon(Icons.check),
                  label: const Text('Concluir'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
