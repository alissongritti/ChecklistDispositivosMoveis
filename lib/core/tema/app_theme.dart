// lib/core/tema/app_theme.dart
import 'package:flutter/material.dart';

/// Cor de marca: verde-azulado, remete a dinheiro/lucro sem cair no verde clichê.
const Color corMarca = Color(0xFF0F766E);

/// Cores "semânticas" do app (sucesso, aviso, erro, categorias).
///
/// Cada tema tem a sua versão: no escuro usamos tons mais claros para manter
/// o contraste adequado sobre fundos escuros. Nunca use `Colors.green` etc.
/// direto nas telas; use `context.semantica`.
@immutable
class CoresApp extends ThemeExtension<CoresApp> {
  const CoresApp({
    required this.sucesso,
    required this.aviso,
    required this.perigo,
    required this.info,
    required this.profissional,
    required this.estudos,
    required this.pessoal,
    required this.geral,
  });

  final Color sucesso;
  final Color aviso;
  final Color perigo;
  final Color info;
  final Color profissional;
  final Color estudos;
  final Color pessoal;
  final Color geral;

  static const CoresApp claro = CoresApp(
    sucesso: Color(0xFF2E7D32),
    aviso: Color(0xFF9A5B00),
    perigo: Color(0xFFC62828),
    info: Color(0xFF1565C0),
    profissional: Color(0xFF1565C0),
    estudos: Color(0xFF7B1FA2),
    pessoal: Color(0xFF2E7D32),
    geral: Color(0xFFB25000),
  );

  static const CoresApp escuro = CoresApp(
    sucesso: Color(0xFF81C784),
    aviso: Color(0xFFFFB74D),
    perigo: Color(0xFFEF9A9A),
    info: Color(0xFF90CAF9),
    profissional: Color(0xFF90CAF9),
    estudos: Color(0xFFCE93D8),
    pessoal: Color(0xFF81C784),
    geral: Color(0xFFFFB74D),
  );

  @override
  CoresApp copyWith({
    Color? sucesso,
    Color? aviso,
    Color? perigo,
    Color? info,
    Color? profissional,
    Color? estudos,
    Color? pessoal,
    Color? geral,
  }) {
    return CoresApp(
      sucesso: sucesso ?? this.sucesso,
      aviso: aviso ?? this.aviso,
      perigo: perigo ?? this.perigo,
      info: info ?? this.info,
      profissional: profissional ?? this.profissional,
      estudos: estudos ?? this.estudos,
      pessoal: pessoal ?? this.pessoal,
      geral: geral ?? this.geral,
    );
  }

  @override
  CoresApp lerp(ThemeExtension<CoresApp>? other, double t) {
    if (other is! CoresApp) return this;
    return CoresApp(
      sucesso: Color.lerp(sucesso, other.sucesso, t)!,
      aviso: Color.lerp(aviso, other.aviso, t)!,
      perigo: Color.lerp(perigo, other.perigo, t)!,
      info: Color.lerp(info, other.info, t)!,
      profissional: Color.lerp(profissional, other.profissional, t)!,
      estudos: Color.lerp(estudos, other.estudos, t)!,
      pessoal: Color.lerp(pessoal, other.pessoal, t)!,
      geral: Color.lerp(geral, other.geral, t)!,
    );
  }
}

/// Atalhos para acessar tema/cores a partir de qualquer `BuildContext`.
extension TemaContexto on BuildContext {
  ThemeData get tema => Theme.of(this);
  ColorScheme get cores => Theme.of(this).colorScheme;
  TextTheme get textos => Theme.of(this).textTheme;
  bool get escuro => Theme.of(this).brightness == Brightness.dark;

  CoresApp get semantica =>
      Theme.of(this).extension<CoresApp>() ??
      (escuro ? CoresApp.escuro : CoresApp.claro);
}

class AppTheme {
  const AppTheme._();

  static ThemeData claro() => _construir(Brightness.light);
  static ThemeData escuro() => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brilho) {
    final esquema = ColorScheme.fromSeed(
      seedColor: corMarca,
      brightness: brilho,
    );

    return ThemeData(
      colorScheme: esquema,
      scaffoldBackgroundColor: esquema.surface,
      extensions: <ThemeExtension<dynamic>>[
        brilho == Brightness.dark ? CoresApp.escuro : CoresApp.claro,
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: esquema.surface,
        foregroundColor: esquema.onSurface,
        elevation: 0,
        scrolledUnderElevation: 2,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: esquema.surfaceContainer,
        indicatorColor: esquema.secondaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
