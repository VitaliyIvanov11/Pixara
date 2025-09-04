import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixara/main.dart';

void main() {
  testWidgets('Pixara app renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PixaraApp());
    // Expect at least a MaterialApp and a Scaffold to appear
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
