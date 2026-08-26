// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:felix_pdf_toolkit/main.dart';

void main() {
  testWidgets('displays the PDF Toolkit home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PdfToolkitApp());

    expect(find.text('FelixPDFtoolkit'), findsOneWidget);
    expect(find.text('Scanner'), findsOneWidget);
    expect(find.text('Fusionner'), findsOneWidget);
  });
}
