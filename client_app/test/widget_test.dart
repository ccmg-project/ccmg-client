import 'package:flutter_test/flutter_test.dart';
import 'package:client_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ClientApp()),
    );
    await tester.pump();
    expect(find.byType(ClientApp), findsNothing); // placeholder test
  });
}
