// lib/features/servicos/presentation/categorias.dart
import 'package:flutter/material.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

// Reexporta a parte sem Flutter, para as telas importarem um arquivo só.
export '../models/categoria.dart';

IconData iconeCategoria(String chave) {
  switch (chave.toLowerCase()) {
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

/// Cor da categoria no tema atual (claro ou escuro).
Color corCategoria(CoresApp cores, String chave) {
  switch (chave.toLowerCase()) {
    case 'profissional':
      return cores.profissional;
    case 'estudos':
      return cores.estudos;
    case 'pessoal':
      return cores.pessoal;
    default:
      return cores.geral;
  }
}
