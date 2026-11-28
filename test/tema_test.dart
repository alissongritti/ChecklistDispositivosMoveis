import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/core/tema/app_theme.dart';
import 'package:lucro_certo/core/tema/tema_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final claro = la > lb ? la : lb;
  final escuro = la > lb ? lb : la;
  return (claro + 0.05) / (escuro + 0.05);
}

void main() {
  group('TemaController', () {
    test('começa seguindo o sistema', () async {
      SharedPreferences.setMockInitialValues({});
      final c = TemaController();
      await c.carregar();
      expect(c.modo, ThemeMode.system);
    });

    test('persiste a escolha e outro controller a recupera', () async {
      SharedPreferences.setMockInitialValues({});
      final c = TemaController();
      await c.definir(ThemeMode.dark);
      expect(c.modo, ThemeMode.dark);

      final outro = TemaController();
      await outro.carregar();
      expect(outro.modo, ThemeMode.dark);
    });

    test('alternar vai de claro para escuro e vice-versa', () async {
      SharedPreferences.setMockInitialValues({});
      final c = TemaController();
      await c.alternar(Brightness.light);
      expect(c.modo, ThemeMode.dark);
      await c.alternar(Brightness.dark);
      expect(c.modo, ThemeMode.light);
    });

    test('notifica os ouvintes ao mudar', () async {
      SharedPreferences.setMockInitialValues({});
      final c = TemaController();
      var chamadas = 0;
      c.addListener(() => chamadas++);
      await c.definir(ThemeMode.light);
      await c.definir(ThemeMode.light); // igual: não notifica de novo
      expect(chamadas, 1);
    });

    test('valor salvo inválido cai para "sistema"', () {
      expect(TemaController.deTexto('qualquer coisa'), ThemeMode.system);
      expect(TemaController.deTexto(null), ThemeMode.system);
    });
  });

  group('AppTheme', () {
    test('claro e escuro têm brilho e cores semânticas próprios', () {
      final claro = AppTheme.claro();
      final escuro = AppTheme.escuro();
      expect(claro.brightness, Brightness.light);
      expect(escuro.brightness, Brightness.dark);
      expect(claro.extension<CoresApp>(), isNotNull);
      expect(escuro.extension<CoresApp>()!.sucesso, CoresApp.escuro.sucesso);
    });

    test(
      'cores semânticas têm contraste AA (4,5:1) sobre o fundo e o cartão',
      () {
        for (final tema in [AppTheme.claro(), AppTheme.escuro()]) {
          final cs = tema.colorScheme;
          final c = tema.extension<CoresApp>()!;
          final cores = {
            'sucesso': c.sucesso,
            'aviso': c.aviso,
            'perigo': c.perigo,
            'info': c.info,
            'profissional': c.profissional,
            'estudos': c.estudos,
            'pessoal': c.pessoal,
            'geral': c.geral,
          };
          cores.forEach((nome, cor) {
            expect(
              _contraste(cor, cs.surface),
              greaterThanOrEqualTo(4.5),
              reason: '$nome sobre surface (${tema.brightness})',
            );
            expect(
              _contraste(cor, cs.surfaceContainerLow),
              greaterThanOrEqualTo(4.5),
              reason: '$nome sobre cartão (${tema.brightness})',
            );
          });
        }
      },
    );
  });
}
