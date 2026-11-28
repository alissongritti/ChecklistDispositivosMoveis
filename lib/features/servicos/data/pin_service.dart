// lib/features/servicos/data/pin_service.dart
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resultado de uma tentativa de PIN.
class ResultadoPin {
  final bool ok;
  final bool bloqueado;
  final int tentativasRestantes;
  final Duration? bloqueioRestante;

  const ResultadoPin._(
    this.ok,
    this.bloqueado,
    this.tentativasRestantes,
    this.bloqueioRestante,
  );

  const ResultadoPin.correto() : this._(true, false, 0, null);
  const ResultadoPin.incorreto(int restantes)
    : this._(false, false, restantes, null);
  const ResultadoPin.bloqueado(Duration restante)
    : this._(false, true, 0, restante);
}

/// Cuida do PIN de acesso.
///
/// Melhorias em relação à versão inicial (PIN em texto puro):
/// - o PIN é guardado como hash SHA-256 com "sal" aleatório;
/// - após 5 erros o acesso é bloqueado (30 s, dobrando a cada novo bloqueio,
///   até 15 min);
/// - o PIN pode ser desativado ou trocado em Ajustes;
/// - PINs antigos (texto puro) são aceitos e convertidos no primeiro uso.
///
/// Importante: um PIN de 4 dígitos protege contra curiosos, não contra quem
/// tem acesso ao arquivo do aparelho. Os dados do banco não são criptografados.
class PinService {
  const PinService._();

  static const String _kHash = 'pin_hash';
  static const String _kSalt = 'pin_salt';
  static const String _kLegado = 'user_pin'; // versão antiga, texto puro
  static const String _kAtivo = 'pin_ativo';
  static const String _kTentativas = 'pin_tentativas';
  static const String _kBloqueios = 'pin_bloqueios';
  static const String _kBloqueioAte = 'pin_bloqueio_ate';

  static const int maxTentativas = 5;
  static const int _bloqueioBaseSegundos = 30;
  static const int _bloqueioMaxSegundos = 900;

  static String _hash(String salt, String pin) =>
      sha256.convert(utf8.encode('$salt:$pin')).toString();

  static String _novoSalt() {
    final r = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  /// Existe um PIN cadastrado (novo ou antigo)?
  static Future<bool> existePin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kHash) != null || prefs.getString(_kLegado) != null;
  }

  /// O usuário quer proteção por PIN? Padrão: sim, até ele dizer o contrário.
  static Future<bool> pinAtivo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kAtivo) ?? true;
  }

  static Future<void> definirAtivo(bool ativo) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAtivo, ativo);
  }

  /// Cadastra (ou troca) o PIN e reativa a proteção.
  static Future<void> definirPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = _novoSalt();
    await prefs.setString(_kSalt, salt);
    await prefs.setString(_kHash, _hash(salt, pin));
    await prefs.remove(_kLegado);
    await prefs.setBool(_kAtivo, true);
    await _zerarContadores(prefs);
  }

  static Future<void> _zerarContadores(SharedPreferences prefs) async {
    await prefs.remove(_kTentativas);
    await prefs.remove(_kBloqueios);
    await prefs.remove(_kBloqueioAte);
  }

  /// Quanto tempo falta de bloqueio (null = liberado).
  static Future<Duration?> bloqueioRestante() async {
    final prefs = await SharedPreferences.getInstance();
    final ate = prefs.getInt(_kBloqueioAte) ?? 0;
    final agora = DateTime.now().millisecondsSinceEpoch;
    return ate > agora ? Duration(milliseconds: ate - agora) : null;
  }

  static Future<ResultadoPin> validar(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final agora = DateTime.now().millisecondsSinceEpoch;

    final ate = prefs.getInt(_kBloqueioAte) ?? 0;
    if (ate > agora) {
      return ResultadoPin.bloqueado(Duration(milliseconds: ate - agora));
    }

    var correto = false;
    final hash = prefs.getString(_kHash);
    final salt = prefs.getString(_kSalt);
    if (hash != null && salt != null) {
      correto = _hash(salt, pin) == hash;
    } else {
      final legado = prefs.getString(_kLegado);
      if (legado != null && legado == pin) {
        correto = true;
        await definirPin(pin); // migra para o formato seguro
      }
    }

    if (correto) {
      await _zerarContadores(prefs);
      return const ResultadoPin.correto();
    }

    final int tentativas = (prefs.getInt(_kTentativas) ?? 0) + 1;
    if (tentativas >= maxTentativas) {
      final bloqueios = (prefs.getInt(_kBloqueios) ?? 0) + 1;
      final segundos = min(
        _bloqueioMaxSegundos,
        _bloqueioBaseSegundos * (1 << min(bloqueios - 1, 5)),
      );
      await prefs.setInt(_kBloqueios, bloqueios);
      await prefs.setInt(_kTentativas, 0);
      await prefs.setInt(_kBloqueioAte, agora + segundos * 1000);
      return ResultadoPin.bloqueado(Duration(seconds: segundos));
    }

    await prefs.setInt(_kTentativas, tentativas);
    return ResultadoPin.incorreto(maxTentativas - tentativas);
  }
}
