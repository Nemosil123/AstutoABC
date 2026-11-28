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
import 'package:provider/provider.dart';

import '../models/difficulty.dart';
import '../models/letter_case.dart';
import '../models/lotto_list.dart';
import '../providers/lists_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/big_button.dart';
import '../widgets/difficulty_button.dart';
import '../widgets/letter_case_button.dart';
import '../widgets/list_card.dart';
import '../widgets/long_press_parents_button.dart';
import 'game_screen.dart';
import 'parents_zone_screen.dart';

/// Pantalla de Inicio: Selección de Juego.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int? _selectedListId;

  /// Tipo de letra preseleccionado al empezar un juego: minúsculas.
  LetterCase _letterCase = LetterCase.lower;

  /// Nivel de dificultad preseleccionado: Piedra (menos tarjetas por pantalla).
  Difficulty _difficulty = Difficulty.piedra;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ListsProvider>().loadLists();
    });
  }

  void _play(LottoList list) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
            list: list, letterCase: _letterCase, difficulty: _difficulty),
      ),
    );
  }

  void _openParents() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ParentsZoneScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listsProvider = context.watch<ListsProvider>();
    final lists = listsProvider.lists;

    // Ajusta la selección si la lista elegida desaparece.
    final selectedId = _selectedListId;
    LottoList? selected;
    if (selectedId != null) {
      for (final l in lists) {
        if (l.id == selectedId) selected = l;
      }
      if (selected == null) _selectedListId = null;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lotto de Lectoescritura'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: LongPressParentsButton(onUnlock: _openParents),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const _SectionTitle(title: 'Elige una lista', emoji: '📚'),
              const SizedBox(height: 10),
              Expanded(
                child: lists.isEmpty
                    ? _EmptyLists(onCreate: _openParents)
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 280,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 1.25,
                        ),
                        itemCount: lists.length,
                        itemBuilder: (context, index) {
                          final list = lists[index];
                          final color = AppColors
                              .pastels[index % AppColors.pastels.length];
                          return ListCard(
                            list: list,
                            selected: list.id == _selectedListId,
                            color: color,
                            onTap: () =>
                                setState(() => _selectedListId = list.id),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 14),
              const _SectionTitle(title: 'Elige el tipo de letra', emoji: '🔡'),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  for (final lc in LetterCase.values) ...<Widget>[
                    Expanded(
                      child: LetterCaseButton(
                        letterCase: lc,
                        selected: _letterCase == lc,
                        onTap: () => setState(() => _letterCase = lc),
                      ),
                    ),
                    if (lc != LetterCase.values.last) const SizedBox(width: 12),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              const _SectionTitle(title: 'Elige la dificultad', emoji: '🏅'),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  for (final difficulty in Difficulty.values) ...<Widget>[
                    Expanded(
                      child: DifficultyButton(
                        difficulty: difficulty,
                        selected: _difficulty == difficulty,
                        onTap: () => setState(() => _difficulty = difficulty),
                      ),
                    ),
                    if (difficulty != Difficulty.values.last)
                      const SizedBox(width: 12),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              BigButton(
                label: '¡Jugar!',
                icon: Icons.play_arrow_rounded,
                color: AppColors.coral,
                fontSize: 26,
                expanded: true,
                onPressed: (selected != null && selected.canPlay)
                    ? () => _play(selected!)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.emoji});

  final String title;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontFamily: 'Fredoka',
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppColors.ink)),
      ],
    );
  }
}

class _EmptyLists extends StatelessWidget {
  const _EmptyLists({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('📭', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 10),
          const Text('No hay listas todavía',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink)),
          const SizedBox(height: 12),
          BigButton(
            label: 'Crear lista nueva',
            icon: Icons.add,
            color: AppColors.mint,
            onPressed: onCreate,
          ),
        ],
      ),
    );
  }
}
