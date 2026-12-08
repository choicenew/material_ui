import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Card renders normally without MaterialSurfaceDecorator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Card(child: Text('Plain Card')),
        ),
      ),
    );
    expect(find.text('Plain Card'), findsOneWidget);
  });

  testWidgets('Card invokes MaterialSurfaceDecorator.cardBuilder when provided', (
    WidgetTester tester,
  ) async {
    bool called = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: <ThemeExtension<dynamic>>[
            MaterialSurfaceDecorator(
              cardBuilder: (BuildContext context, Widget child, ShapeBorder? shape) {
                called = true;
                return DecoratedBox(
                  key: const Key('glass_card_wrapper'),
                  decoration: const BoxDecoration(),
                  child: child,
                );
              },
            ),
          ],
        ),
        home: const Scaffold(
          body: Card(child: Text('Glass Card')),
        ),
      ),
    );

    expect(called, isTrue);
    expect(find.byKey(const Key('glass_card_wrapper')), findsOneWidget);
    expect(find.text('Glass Card'), findsOneWidget);
  });

  testWidgets('Dialog invokes MaterialSurfaceDecorator.dialogBuilder when provided', (
    WidgetTester tester,
  ) async {
    bool called = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: <ThemeExtension<dynamic>>[
            MaterialSurfaceDecorator(
              dialogBuilder: (BuildContext context, Widget child, ShapeBorder? shape) {
                called = true;
                return SizedBox(
                  key: const Key('glass_dialog_wrapper'),
                  child: child,
                );
              },
            ),
          ],
        ),
        home: const Scaffold(
          body: Dialog(child: Text('Glass Dialog')),
        ),
      ),
    );

    expect(called, isTrue);
    expect(find.byKey(const Key('glass_dialog_wrapper')), findsOneWidget);
    expect(find.text('Glass Dialog'), findsOneWidget);
  });

  testWidgets('BottomSheet invokes MaterialSurfaceDecorator.bottomSheetBuilder when provided', (
    WidgetTester tester,
  ) async {
    bool called = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: <ThemeExtension<dynamic>>[
            MaterialSurfaceDecorator(
              bottomSheetBuilder: (BuildContext context, Widget child, ShapeBorder? shape) {
                called = true;
                return SizedBox(
                  key: const Key('glass_sheet_wrapper'),
                  child: child,
                );
              },
            ),
          ],
        ),
        home: Scaffold(
          body: BottomSheet(
            onClosing: () {},
            builder: (BuildContext context) => const Text('Glass Sheet'),
          ),
        ),
      ),
    );

    expect(called, isTrue);
    expect(find.byKey(const Key('glass_sheet_wrapper')), findsOneWidget);
    expect(find.text('Glass Sheet'), findsOneWidget);
  });
}
