import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucro_certo/core/constantes.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';

import '../../data/pin_service.dart';
import '../widgets/campo_pin.dart';
import 'tela_home.dart';

enum _Etapa { carregando, criar, confirmar, entrar }

/// Porta de entrada do app. Se o PIN estiver desativado nos Ajustes, segue
/// direto para a Home. No primeiro acesso o usuário pode criar um PIN ou
/// escolher "Agora não".
class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _pinKey = GlobalKey<CampoPinState>();
  _Etapa _etapa = _Etapa.carregando;
  String? _primeiroPin;
  String? _erro;
  int _segundosBloqueio = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _iniciar();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _iniciar() async {
    final ativo = await PinService.pinAtivo();
    final existe = await PinService.existePin();
    if (!mounted) return;
    if (!ativo) {
      _irParaHome();
      return;
    }
    setState(() => _etapa = existe ? _Etapa.entrar : _Etapa.criar);
    final restante = await PinService.bloqueioRestante();
    if (restante != null && mounted) _iniciarContagem(restante);
  }

  void _iniciarContagem(Duration restante) {
    _timer?.cancel();
    setState(() => _segundosBloqueio = restante.inSeconds + 1);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _segundosBloqueio--;
        if (_segundosBloqueio <= 0) {
          _segundosBloqueio = 0;
          _erro = null;
          t.cancel();
        }
      });
    });
  }

  void _irParaHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const TelaHome()),
    );
  }

  Future<void> _aoCompletar(String pin) async {
    switch (_etapa) {
      case _Etapa.carregando:
        return;
      case _Etapa.criar:
        setState(() {
          _primeiroPin = pin;
          _etapa = _Etapa.confirmar;
          _erro = null;
        });
        _pinKey.currentState?.limpar();
      case _Etapa.confirmar:
        if (pin == _primeiroPin) {
          await PinService.definirPin(pin);
          if (mounted) _irParaHome();
        } else {
          setState(() {
            _primeiroPin = null;
            _etapa = _Etapa.criar;
            _erro = 'Os PINs não conferem. Comece de novo.';
          });
          _pinKey.currentState?.limpar();
        }
      case _Etapa.entrar:
        final r = await PinService.validar(pin);
        if (!mounted) return;
        if (r.ok) {
          _irParaHome();
        } else if (r.bloqueado) {
          setState(() => _erro = 'Muitas tentativas incorretas.');
          _iniciarContagem(r.bloqueioRestante ?? const Duration(seconds: 30));
          _pinKey.currentState?.limpar();
        } else {
          setState(
            () => _erro =
                'PIN incorreto. Restam ${r.tentativasRestantes} tentativa(s).',
          );
          _pinKey.currentState?.limpar();
        }
    }
  }

  Future<void> _agoraNao() async {
    await PinService.definirAtivo(false);
    if (mounted) _irParaHome();
  }

  String get _titulo {
    switch (_etapa) {
      case _Etapa.criar:
        return 'Crie seu PIN de acesso';
      case _Etapa.confirmar:
        return 'Confirme seu PIN';
      default:
        return 'Bem-vindo de volta!';
    }
  }

  String get _subtitulo {
    switch (_etapa) {
      case _Etapa.criar:
        return 'Escolha 4 dígitos para proteger seus dados.';
      case _Etapa.confirmar:
        return 'Digite os mesmos 4 dígitos novamente.';
      default:
        return 'Digite seu PIN para entrar.';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_etapa == _Etapa.carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final bloqueado = _segundosBloqueio > 0;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.savings_outlined,
                  size: 72,
                  color: context.cores.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  nomeApp,
                  style: context.textos.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.cores.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(_titulo, style: context.textos.titleLarge),
                const SizedBox(height: 6),
                Text(
                  _subtitulo,
                  textAlign: TextAlign.center,
                  style: context.textos.bodyMedium?.copyWith(
                    color: context.cores.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                CampoPin(
                  key: _pinKey,
                  habilitado: !bloqueado,
                  onCompleto: _aoCompletar,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: Text(
                    bloqueado
                        ? '${_erro ?? 'Acesso bloqueado.'}\nTente novamente em $_segundosBloqueio s.'
                        : (_erro ?? ''),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.cores.error),
                  ),
                ),
                if (_etapa == _Etapa.criar)
                  TextButton(
                    onPressed: _agoraNao,
                    child: const Text('Agora não (entrar sem PIN)'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
