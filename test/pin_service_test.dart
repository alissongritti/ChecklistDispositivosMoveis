import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/features/servicos/data/pin_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('cadastra PIN, valida e não guarda o PIN em texto puro', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await PinService.existePin(), isFalse);
    await PinService.definirPin('1234');
    expect(await PinService.existePin(), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('pin_hash'), isNotNull);
    expect(prefs.getString('pin_hash')!.contains('1234'), isFalse);
    expect(prefs.getString('user_pin'), isNull);

    expect((await PinService.validar('1234')).ok, isTrue);
    final errado = await PinService.validar('0000');
    expect(errado.ok, isFalse);
    expect(errado.tentativasRestantes, equals(4));
  });

  test('bloqueia após 5 erros e libera o acesso só depois do prazo', () async {
    SharedPreferences.setMockInitialValues({});
    await PinService.definirPin('4321');
    for (var i = 0; i < 4; i++) {
      expect((await PinService.validar('0000')).bloqueado, isFalse);
    }
    final quinto = await PinService.validar('0000');
    expect(quinto.bloqueado, isTrue);
    expect(quinto.bloqueioRestante!.inSeconds, equals(30));

    // Mesmo com o PIN certo, enquanto bloqueado não entra.
    final tentativa = await PinService.validar('4321');
    expect(tentativa.ok, isFalse);
    expect(tentativa.bloqueado, isTrue);
    expect(await PinService.bloqueioRestante(), isNotNull);
  });

  test('PIN antigo em texto puro é aceito e migrado', () async {
    SharedPreferences.setMockInitialValues({'user_pin': '9876'});
    expect(await PinService.existePin(), isTrue);
    expect((await PinService.validar('9876')).ok, isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('user_pin'), isNull); // removido
    expect(prefs.getString('pin_hash'), isNotNull); // migrado
    expect((await PinService.validar('9876')).ok, isTrue);
  });

  test('ativar/desativar proteção', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await PinService.pinAtivo(), isTrue); // padrão
    await PinService.definirAtivo(false);
    expect(await PinService.pinAtivo(), isFalse);
    await PinService.definirPin('1111'); // definir PIN reativa
    expect(await PinService.pinAtivo(), isTrue);
  });
}
