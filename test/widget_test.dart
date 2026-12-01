import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:party_stock/main.dart';
import 'package:party_stock/services/app_state.dart';

void main() {
  testWidgets('PartyStock app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const PartyStockApp(),
      ),
    );

    expect(find.text('PartyStock'), findsWidgets);
  });
}
