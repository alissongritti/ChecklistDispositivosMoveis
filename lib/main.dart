import 'package:flutter/material.dart';
import 'features/servicos/presentation/screens/tela_login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WorkLogApp());
}

class WorkLogApp extends StatelessWidget {
  const WorkLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WorkLog & Rotina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const TelaLogin(),
    );
  }
}