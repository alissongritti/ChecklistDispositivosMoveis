import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

/// Indicador de bolinhas + teclado numérico para digitar o PIN.
/// Chama [onCompleto] ao digitar o último dígito. Para apagar as bolinhas
/// depois de validar, use uma `GlobalKey<CampoPinState>` e chame `limpar()`.
class CampoPin extends StatefulWidget {
  const CampoPin({
    super.key,
    required this.onCompleto,
    this.habilitado = true,
    this.tamanho = 4,
  });

  final ValueChanged<String> onCompleto;
  final bool habilitado;
  final int tamanho;

  @override
  State<CampoPin> createState() => CampoPinState();
}

class CampoPinState extends State<CampoPin> {
  String _digitos = '';

  void limpar() => setState(() => _digitos = '');

  void _toque(String digito) {
    if (!widget.habilitado || _digitos.length >= widget.tamanho) return;
    HapticFeedback.selectionClick();
    setState(() => _digitos += digito);
    if (_digitos.length == widget.tamanho) widget.onCompleto(_digitos);
  }

  void _apagar() {
    if (!widget.habilitado || _digitos.isEmpty) return;
    setState(() => _digitos = _digitos.substring(0, _digitos.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final cores = context.cores;

    Widget tecla(String digito) => SizedBox(
      width: 76,
      height: 64,
      child: TextButton(
        onPressed: widget.habilitado ? () => _toque(digito) : null,
        style: TextButton.styleFrom(shape: const CircleBorder()),
        child: Text(digito, style: context.textos.headlineSmall),
      ),
    );

    Widget linha(List<String> digitos) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (final d in digitos) tecla(d)],
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.tamanho; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _digitos.length
                      ? cores.primary
                      : Colors.transparent,
                  border: Border.all(color: cores.primary, width: 2),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        linha(['1', '2', '3']),
        linha(['4', '5', '6']),
        linha(['7', '8', '9']),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 76, height: 64),
            tecla('0'),
            SizedBox(
              width: 76,
              height: 64,
              child: IconButton(
                tooltip: 'Apagar',
                onPressed: widget.habilitado ? _apagar : null,
                icon: const Icon(Icons.backspace_outlined),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Abre um diálogo que pede um PIN de 4 dígitos. Devolve o PIN digitado ou
/// null se o usuário cancelar.
Future<String?> pedirPin(
  BuildContext context, {
  required String titulo,
  String? mensagem,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mensagem != null) ...[
              Text(mensagem, textAlign: TextAlign.center),
              const SizedBox(height: 16),
            ],
            CampoPin(onCompleto: (pin) => Navigator.of(ctx).pop(pin)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    ),
  );
}
