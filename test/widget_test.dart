import 'package:flutter_test/flutter_test.dart';
import 'package:fira_parking/main.dart';

void main() {
  testWidgets('FIRA Parking affiche le tableau de bord', (tester) async {
    await tester.pumpWidget(const FiraParkingApp());
    expect(find.text('Bonjour, gestionnaire 👋'), findsOneWidget);
    expect(find.text('Occupation du parking'), findsOneWidget);
    expect(find.text('Places totales'), findsOneWidget);
  });
}
