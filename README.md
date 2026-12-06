# Alunos:
- Alisson Franco Gritti
- João Pedro Souza dos Anjos

# Lucro Certo

App Flutter para **prestadores de serviço** acompanharem tarefas, agenda e,
principalmente, **quanto ganharam, gastaram e lucraram** em qualquer período.
Funciona 100% offline (SQLite) e tem tema **claro e escuro**.

## Funcionalidades

**Agenda**
- Calendário em modo mês ou semana (semana começa na segunda).
- Pontinhos nos dias com tarefas (verde = tudo concluído).
- O botão "Nova tarefa" já cria na data selecionada.
- Resumo do dia (quantidade de tarefas e lucro).

**Tarefas**
- Título (único obrigatório), categoria, data, horário, prioridade, cliente,
  telefone (ligar / WhatsApp), endereço (abrir no mapa), valores, observações.
- Ao concluir um serviço abre o painel **"Concluir serviço"** (recebido, gastos,
  horas, pago ou a receber) com lucro calculado na hora.
- Selo "Pago / A receber" tocável direto na lista.
- Busca (sem diferenciar acentos) e filtros por situação e categoria.
- Deslizar: direita = arquivar, esquerda = excluir, ambos com "Desfazer".
- Duplicar tarefa.

**Relatórios**
- Períodos: hoje, semana, mês, ano, personalizado, tudo — com setas para
  navegar (mês anterior, semana seguinte...).
- Lucro, recebido, a receber, gastos, horas, lucro por dia / hora, ticket
  médio, retorno sobre gastos.
- Comparação com o período anterior.
- Gráfico de lucro por dia/mês, receita por categoria, mais e menos
  lucrativo, melhor rendimento por hora, produtividade.
- Exportar: PDF (compartilhar ou imprimir), resumo por WhatsApp, copiar texto.

**Ajustes**
- Tema Claro / Escuro / Sistema (também há um atalho sol/lua nas telas).
- PIN com hash + bloqueio após 5 erros; ativar, desativar e trocar.
- Copiar todos os dados em CSV; apagar todos os dados.

## Regras de cálculo

| Indicador | Regra |
|---|---|
| Recebido | valor cobrado dos serviços **pagos** |
| A receber | valor cobrado dos serviços **não pagos** |
| Lucro | recebido − gastos |
| Horas | soma das horas de serviços **concluídos** |
| Lucro por dia | lucro ÷ dias **decorridos** do período (mês em andamento não divide por 30) |
| Lucro por hora | lucro dos concluídos com horas ÷ suas horas |
| Mais/menos lucrativo | serviços concluídos com valor cobrado, por lucro (cobrado − gasto) |

O período usa a data da tarefa (`dataAgendamento`). Tarefas arquivadas
continuam contando nos relatórios.

## Estrutura

```
lib/
  app.dart, main.dart
  core/            tema (claro/escuro), constantes, utilitários
  features/servicos/
    data/          banco SQLite (v3), serviço de PIN
    domain/        cálculos, exportação CSV
    models/        Servico, Intervalo/PeriodoFiltro, categorias
    presentation/  telas, widgets, relatório (texto e PDF)
test/              lógica pura + widgets
```

O banco está na **versão 3**. Quem já tem o app instalado é migrado
automaticamente (novas colunas: `prioridade`, `horario`, `telefone`).

## Rodando

```bash
flutter pub get
flutter run
flutter test
```

Novas dependências: `crypto` (hash do PIN), `pdf` e `printing` (relatório PDF).

## Limitações conhecidas / próximos passos

- Anexo ainda é só um campo de texto (falta seletor de foto/arquivo).
- Os dados não são criptografados e não há backup na nuvem (use o CSV).
- Sem notificações/lembretes, tarefas recorrentes, clientes e metas.
- O PIN protege contra curiosos, não contra quem tem acesso ao arquivo do banco.

## Capturas de tela

Salve as imagens em `docs/screenshots/`:

| Agenda | Tarefas | Relatórios | Configurações 
|---|---|---|---|
| ![](docs/screenshots/agenda.jpg) | ![](docs/screenshots/tarefas.jpg) | ![](docs/screenshots/relatorio.jpg) | ![](docs/screenshots/config.jpg) |
