// lib/features/servicos/models/categoria.dart

/// Categorias aceitas pelo app (valor gravado no banco = chave minúscula).
const List<String> chavesCategorias = [
  'profissional',
  'estudos',
  'pessoal',
  'geral',
];

String nomeCategoria(String chave) {
  switch (chave.toLowerCase()) {
    case 'profissional':
      return 'Profissional';
    case 'estudos':
      return 'Estudos';
    case 'pessoal':
      return 'Pessoal';
    default:
      return 'Geral';
  }
}

String nomePrioridade(int prioridade) {
  switch (prioridade) {
    case 0:
      return 'Baixa';
    case 2:
      return 'Alta';
    default:
      return 'Média';
  }
}
