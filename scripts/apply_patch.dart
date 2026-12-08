import 'dart:io';

void main() {
  _patchPubspec();
  _patchTestConfig();
  _patchBarrel();
  _patchCard();
  _patchDialog();
  _patchBottomSheet();
  stdout.writeln('Successfully applied MaterialSurfaceDecorator patches.');
}

void _patchPubspec() {
  for (final path in ['pubspec.yaml', 'example/pubspec.yaml']) {
    final file = File(path);
    if (!file.existsSync()) continue;
    var content = file.readAsStringSync();
    final updated = content.replaceAll(
      RegExp(r'  flutter_goldens:\r?\n    path: [^\r\n]+\r?\n'),
      '',
    );
    if (updated != content) {
      file.writeAsStringSync(updated);
      stdout.writeln('Patched $path (removed local flutter_goldens path).');
    }
  }
}

void _patchTestConfig() {
  final file = File('test/flutter_test_config.dart');
  if (!file.existsSync()) return;
  file.writeAsStringSync('''// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await testMain();
}
''');
  stdout.writeln('Patched test/flutter_test_config.dart (bypassed flutter_goldens).');
}

void _patchBarrel() {
  final file = File('lib/material_ui.dart');
  var content = file.readAsStringSync();
  const exportLine = "export 'src/surface_decorator.dart';";
  if (content.contains(exportLine)) return;
  const anchor = "export 'src/stepper.dart';";
  if (!content.contains(anchor)) {
    throw StateError('Anchor not found in lib/material_ui.dart');
  }
  content = content.replaceFirst(anchor, '$anchor\n$exportLine');
  file.writeAsStringSync(content);
  stdout.writeln('Patched lib/material_ui.dart.');
}

void _patchCard() {
  final file = File('lib/src/card.dart');
  var content = file.readAsStringSync();
  if (content.contains('MaterialSurfaceDecorator.wrapCard')) return;

  const importAnchor = "import 'theme.dart';";
  if (!content.contains(importAnchor)) {
    throw StateError('Import anchor not found in lib/src/card.dart');
  }
  content = content.replaceFirst(
    importAnchor,
    "$importAnchor\nimport 'surface_decorator.dart';",
  );

  const buildTarget = '''    return Semantics(
      container: semanticContainer,
      child: Padding(
        padding: margin ?? cardTheme.margin ?? defaults.margin!,
        child: Material(
          type: MaterialType.card,
          color: color ?? cardTheme.color ?? defaults.color,
          shadowColor: shadowColor ?? cardTheme.shadowColor ?? defaults.shadowColor,
          surfaceTintColor:
              surfaceTintColor ?? cardTheme.surfaceTintColor ?? defaults.surfaceTintColor,
          elevation: elevation ?? cardTheme.elevation ?? defaults.elevation!,
          shape: shape ?? cardTheme.shape ?? defaults.shape,
          borderOnForeground: borderOnForeground,
          clipBehavior: clipBehavior ?? cardTheme.clipBehavior ?? defaults.clipBehavior!,
          child: Semantics(explicitChildNodes: !semanticContainer, child: child),
        ),
      ),
    );''';

  const buildReplacement = '''    final ShapeBorder? effectiveShape = shape ?? cardTheme.shape ?? defaults.shape;
    return Semantics(
      container: semanticContainer,
      child: Padding(
        padding: margin ?? cardTheme.margin ?? defaults.margin!,
        child: MaterialSurfaceDecorator.wrapCard(
          context,
          Material(
            type: MaterialType.card,
            color: color ?? cardTheme.color ?? defaults.color,
            shadowColor: shadowColor ?? cardTheme.shadowColor ?? defaults.shadowColor,
            surfaceTintColor:
                surfaceTintColor ?? cardTheme.surfaceTintColor ?? defaults.surfaceTintColor,
            elevation: elevation ?? cardTheme.elevation ?? defaults.elevation!,
            shape: effectiveShape,
            borderOnForeground: borderOnForeground,
            clipBehavior: clipBehavior ?? cardTheme.clipBehavior ?? defaults.clipBehavior!,
            child: Semantics(explicitChildNodes: !semanticContainer, child: child),
          ),
          shape: effectiveShape,
        ),
      ),
    );''';

  if (!content.contains(buildTarget)) {
    throw StateError('Card.build target not found in lib/src/card.dart');
  }
  content = content.replaceFirst(buildTarget, buildReplacement);
  file.writeAsStringSync(content);
  stdout.writeln('Patched lib/src/card.dart.');
}

void _patchDialog() {
  final file = File('lib/src/dialog.dart');
  var content = file.readAsStringSync();
  if (content.contains('MaterialSurfaceDecorator.wrapDialog')) return;

  const importAnchor = "import 'theme.dart';";
  if (!content.contains(importAnchor)) {
    throw StateError('Import anchor not found in lib/src/dialog.dart');
  }
  content = content.replaceFirst(
    importAnchor,
    "$importAnchor\nimport 'surface_decorator.dart';",
  );

  const buildTarget = '''          child: ConstrainedBox(
            constraints: boxConstraints,
            child: Material(
              color: backgroundColor ?? dialogTheme.backgroundColor ?? defaults.backgroundColor,
              elevation: elevation ?? dialogTheme.elevation ?? defaults.elevation!,
              shadowColor: shadowColor ?? dialogTheme.shadowColor ?? defaults.shadowColor,
              surfaceTintColor:
                  surfaceTintColor ?? dialogTheme.surfaceTintColor ?? defaults.surfaceTintColor,
              shape: shape ?? dialogTheme.shape ?? defaults.shape!,
              type: MaterialType.card,
              clipBehavior: clipBehavior ?? dialogTheme.clipBehavior ?? defaults.clipBehavior!,
              child: child,
            ),
          ),''';

  const buildReplacement = '''          child: ConstrainedBox(
            constraints: boxConstraints,
            child: Builder(
              builder: (BuildContext context) {
                final ShapeBorder effectiveShape = shape ?? dialogTheme.shape ?? defaults.shape!;
                return MaterialSurfaceDecorator.wrapDialog(
                  context,
                  Material(
                    color: backgroundColor ?? dialogTheme.backgroundColor ?? defaults.backgroundColor,
                    elevation: elevation ?? dialogTheme.elevation ?? defaults.elevation!,
                    shadowColor: shadowColor ?? dialogTheme.shadowColor ?? defaults.shadowColor,
                    surfaceTintColor:
                        surfaceTintColor ?? dialogTheme.surfaceTintColor ?? defaults.surfaceTintColor,
                    shape: effectiveShape,
                    type: MaterialType.card,
                    clipBehavior: clipBehavior ?? dialogTheme.clipBehavior ?? defaults.clipBehavior!,
                    child: child,
                  ),
                  shape: effectiveShape,
                );
              },
            ),
          ),''';

  if (!content.contains(buildTarget)) {
    throw StateError('Dialog.build target not found in lib/src/dialog.dart');
  }
  content = content.replaceFirst(buildTarget, buildReplacement);
  file.writeAsStringSync(content);
  stdout.writeln('Patched lib/src/dialog.dart.');
}

void _patchBottomSheet() {
  final file = File('lib/src/bottom_sheet.dart');
  var content = file.readAsStringSync();
  if (content.contains('MaterialSurfaceDecorator.wrapBottomSheet')) return;

  const importAnchor = "import 'theme.dart';";
  if (!content.contains(importAnchor)) {
    throw StateError('Import anchor not found in lib/src/bottom_sheet.dart');
  }
  content = content.replaceFirst(
    importAnchor,
    "$importAnchor\nimport 'surface_decorator.dart';",
  );

  const buildTarget = '''    if (constraints != null) {
      bottomSheet = Align(''';

  const buildReplacement = '''    bottomSheet = MaterialSurfaceDecorator.wrapBottomSheet(
      context,
      bottomSheet,
      shape: shape,
    );

    if (constraints != null) {
      bottomSheet = Align(''';

  if (!content.contains(buildTarget)) {
    throw StateError('BottomSheet.build target not found in lib/src/bottom_sheet.dart');
  }
  content = content.replaceFirst(buildTarget, buildReplacement);
  file.writeAsStringSync(content);
  stdout.writeln('Patched lib/src/bottom_sheet.dart.');
}
