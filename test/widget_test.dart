import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/app.dart';
import 'package:lucro_certo/core/tema/tema_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Primeiro acesso mostra a criação do PIN', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(LucroCertoApp(tema: TemaController()));
    await tester.pump(); // resolve a leitura do SharedPreferences
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Crie seu PIN de acesso'), findsOneWidget);
    expect(find.text('Agora não (entrar sem PIN)'), findsOneWidget);
  });
}
