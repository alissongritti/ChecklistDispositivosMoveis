import 'package:flutter_test/flutter_test.dart';
import 'package:lucro_certo/main.dart';

void main() {
  testWidgets('Carregamento inicial do app', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkLogApp());
  });
}
