
import 'package:flutter_test/flutter_test.dart';
import 'package:founa_tn/app.dart';

void main() {
  testWidgets('Founa TN app displays correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const FounaApp());

    expect(find.text('Bienvenue sur Founa TN'), findsOneWidget);
  });
}
