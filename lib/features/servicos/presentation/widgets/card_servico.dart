import 'package:flutter/material.dart';
import '../../models/servico.dart';

class CardServico extends StatelessWidget {
  final Servico servico;
  final VoidCallback? onTap;
  final Function(bool?)? onCheckChanged;

  const CardServico({
    super.key,
    required this.servico,
    this.onTap,
    this.onCheckChanged,
  });

  @override
  Widget build(BuildContext context) {
    final temEndereco =
        servico.endereco != null && servico.endereco!.isNotEmpty;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(
          value: servico.statusConclusao,
          onChanged: onCheckChanged,
        ),
        title: Text(
          servico.titulo,
          style: TextStyle(
            decoration:
                servico.statusConclusao ? TextDecoration.lineThrough : null,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Categoria: ${servico.categoria.toUpperCase()}',
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            if (temEndereco)
              Text('Endereço: ${servico.endereco}',
                  style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: servico.valorCobrado > 0
            ? Text(
                'R\$ ${servico.valorCobrado.toStringAsFixed(2)}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green),
              )
            : null,
      ),
    );
  }
}
