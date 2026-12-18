import 'package:flutter_test/flutter_test.dart';
import 'package:passion_du_dessin/app.dart';

void main() {
  testWidgets('Passion du Dessin app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const PassionDuDessinApp());
    expect(find.byType(PassionDuDessinApp), findsOneWidget);
  });
}