// lib/core/tema/tema_controller.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda a escolha de tema (claro, escuro ou seguir o sistema) e persiste
/// no aparelho. O [MaterialApp] escuta este controller e se reconstrói.
class TemaController extends ChangeNotifier {
  TemaController({ThemeMode inicial = ThemeMode.system}) : _modo = inicial;

  static const String _chave = 'tema_modo';

  ThemeMode _modo;
  ThemeMode get modo => _modo;

  /// Lê a preferência salva. Chame antes de `runApp` para evitar "piscar"
  /// o tema errado na abertura.
  Future<void> carregar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _modo = deTexto(prefs.getString(_chave));
    } catch (_) {
      _modo = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> definir(ThemeMode novo) async {
    if (novo == _modo) return;
    _modo = novo;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_chave, paraTexto(novo));
    } catch (_) {
      // Sem persistência o tema ainda vale até fechar o app.
    }
  }

  /// Alterna entre claro e escuro com base no brilho *efetivo* na tela
  /// (útil quando o modo atual é "sistema").
  Future<void> alternar(Brightness brilhoAtual) {
    return definir(
      brilhoAtual == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    );
  }

  static ThemeMode deTexto(String? texto) {
    switch (texto) {
      case 'claro':
        return ThemeMode.light;
      case 'escuro':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String paraTexto(ThemeMode modo) {
    switch (modo) {
      case ThemeMode.light:
        return 'claro';
      case ThemeMode.dark:
        return 'escuro';
      case ThemeMode.system:
        return 'sistema';
    }
  }
}

/// Instância única usada pelo app.
final TemaController temaController = TemaController();
