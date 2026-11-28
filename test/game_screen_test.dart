// Astuto ABC - Aplicación educativa de lectoescritura
// Copyright (C) 2026 Jorge Maganto
//
// Este programa es software libre: puedes redistribuirlo y/o modificarlo
// bajo los términos de la Licencia Pública General de GNU publicada por
// la Free Software Foundation, ya sea la versión 3 de la Licencia, o
// (a tu elección) cualquier versión posterior.
//
// Este programa se distribuye con la esperanza de que sea útil,
// pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
// para más detalles (archivo LICENSE incluido con este programa).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:lotto_lectoescritura/models/difficulty.dart';
import 'package:lotto_lectoescritura/models/item.dart';
import 'package:lotto_lectoescritura/models/letter_case.dart';
import 'package:lotto_lectoescritura/models/list_type.dart';
import 'package:lotto_lectoescritura/models/lotto_list.dart';
import 'package:lotto_lectoescritura/providers/history_provider.dart';
import 'package:lotto_lectoescritura/screens/game_screen.dart';
import 'package:lotto_lectoescritura/theme/app_theme.dart';
import 'package:lotto_lectoescritura/utils/sound_effects.dart';

LottoList makeList(int count) {
  return LottoList(
    id: 1,
    name: 'Test',
    type: ListType.palabras,
    createdAt: DateTime(2024),
    items: <Item>[
      for (var i = 0; i < count; i++)
        Item(id: i, listId: 1, position: i, text: 'w$i'),
    ],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    Future<Object?> noop(MethodCall call) async => null;
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers.global'), noop);
    messenger.setMockMethodCallHandler(
        const MethodChannel('xyz.luan/audioplayers'), noop);
    SoundEffects.instance.enabled = false;
  });

  for (final difficulty in Difficulty.values) {
    testWidgets(
        'GameScreen renderiza tablero ${difficulty.gridLabel} (${difficulty.label})',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ChangeNotifierProvider<HistoryProvider>(
          create: (_) => HistoryProvider(),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: GameScreen(
              list: makeList(difficulty.cardsPerScreen),
              letterCase: LetterCase.lower,
              difficulty: difficulty,
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      // Nombre del nivel visible.
      expect(find.textContaining(difficulty.label), findsWidgets);
    });
  }
}
