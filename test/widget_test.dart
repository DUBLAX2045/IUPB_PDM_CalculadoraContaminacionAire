// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:calculadora_calidad_aire/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('La aplicación se carga y muestra el título principal', (
    WidgetTester tester,
  ) async {
    // Construye la app y renderiza el primer frame
    await tester.pumpWidget(const MyApp());

    // Verifica que aparezca el texto del AppBar
    expect(find.text('Calculadora de Calidad del Aire'), findsOneWidget);
  });
}
