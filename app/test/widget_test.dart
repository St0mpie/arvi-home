import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:arvi_home/app.dart';

void main() {
  testWidgets('placeholder home has no bottom navigation', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ArviHomeApp()));

    expect(find.text('Arvi Home'), findsOneWidget);
    expect(
      find.text(
        'Meal planning, the pantry and the shopping list will live here.',
      ),
      findsOneWidget,
    );
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });
}
