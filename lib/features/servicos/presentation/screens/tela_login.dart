import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tela_home.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _pinController = TextEditingController();
  String? _pinSalvo;
  bool _carregando = true;
  String? _mensagemErro;

  @override
  void initState() {
    super.initState();
    _carregarPin();
  }

  Future<void> _carregarPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pinSalvo = prefs.getString('user_pin');
      _carregando = false;
    });
  }

  Future<void> _salvarEEntrar() async {
    final pin = _pinController.text.trim();
    if (pin.length != 4) {
      setState(() => _mensagemErro = 'Digite um PIN de 4 dígitos');
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    if (_pinSalvo == null) {
      // Primeiro acesso: cadastra PIN
      await prefs.setString('user_pin', pin);
      _navegarHome();
    } else {
      // Validar PIN existente
      if (pin == _pinSalvo) {
        _navegarHome();
      } else {
        setState(() => _mensagemErro = 'PIN incorreto. Tente novamente.');
      }
    }
  }

  void _navegarHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const TelaHome()),
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isPrimeiroAcesso = _pinSalvo == null;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.indigo),
              const SizedBox(height: 16),
              Text(
                isPrimeiroAcesso
                    ? 'Crie seu PIN de Acesso'
                    : 'Bem-vindo de volta!',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isPrimeiroAcesso
                    ? 'Escolha uma senha de 4 dígitos para proteger seu app.'
                    : 'Digite seu PIN de 4 dígitos para entrar.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, letterSpacing: 16),
                  decoration: InputDecoration(
                    counterText: '',
                    errorText: _mensagemErro,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _salvarEEntrar,
                icon: const Icon(Icons.arrow_forward),
                label: Text(isPrimeiroAcesso ? 'Cadastrar e Entrar' : 'Entrar'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
