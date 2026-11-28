import 'package:flutter/material.dart';

import 'tela_agenda.dart';
import 'tela_ajustes.dart';
import 'tela_dashboard.dart';
import 'tela_tarefas.dart';

/// Estrutura principal do app: barra de navegação inferior com 4 abas.
/// As abas ficam vivas (IndexedStack) e se recarregam sozinhas quando o
/// banco muda (veja `BancoServicos.alteracoes`).
class TelaHome extends StatefulWidget {
  const TelaHome({super.key});

  @override
  State<TelaHome> createState() => _TelaHomeState();
}

class _TelaHomeState extends State<TelaHome> {
  int _indice = 0;

  static const List<Widget> _telas = [
    TelaAgenda(),
    TelaTarefas(),
    TelaDashboard(),
    TelaAjustes(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _indice, children: _telas),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) => setState(() => _indice = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Agenda',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tarefas',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Relatórios',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
