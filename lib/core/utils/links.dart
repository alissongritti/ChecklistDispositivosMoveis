// lib/core/utils/links.dart
import 'package:url_launcher/url_launcher.dart';

/// Abre um link em app externo (navegador, discador, WhatsApp, mapas).
/// Devolve false em vez de lançar exceção, para a tela só avisar o usuário.
Future<bool> abrirUrl(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

String somenteDigitos(String texto) => texto.replaceAll(RegExp(r'\D'), '');

Uri uriLigar(String telefone) =>
    Uri(scheme: 'tel', path: somenteDigitos(telefone));

/// wa.me exige o número com DDI. Se vier só com DDD (10 ou 11 dígitos),
/// assumimos Brasil (55).
Uri uriWhatsApp(String telefone, {String? mensagem}) {
  var digitos = somenteDigitos(telefone);
  if (digitos.length == 10 || digitos.length == 11) digitos = '55$digitos';
  final texto = (mensagem == null || mensagem.isEmpty)
      ? ''
      : '?text=${Uri.encodeComponent(mensagem)}';
  return Uri.parse('https://wa.me/$digitos$texto');
}

/// Abre o WhatsApp para escolher o contato e enviar [mensagem].
Uri uriWhatsAppTexto(String mensagem) =>
    Uri.parse('https://wa.me/?text=${Uri.encodeComponent(mensagem)}');

Uri uriMapa(String endereco) => Uri.parse(
  'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(endereco)}',
);
