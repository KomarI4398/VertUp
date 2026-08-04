import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vertup/main.dart';
import 'package:vertup/providers/quest_controller.dart';
import 'package:vertup/providers/settings_provider.dart';

void main() {
  testWidgets('VertUpApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => QuestController()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: const VertUpApp(),
      ),
    );

    // Verify title or loading indicator presence
    expect(find.byType(VertUpApp), findsOneWidget);
  });
}
