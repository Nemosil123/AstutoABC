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
import '../models/game_history.dart';
import '../models/item.dart';
import '../models/letter_case.dart';
import '../models/list_type.dart';
import '../models/lotto_list.dart';
import '../providers/game_controller.dart';
import '../providers/history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';
import '../widgets/draggable_chip.dart';
import '../widgets/target_slot.dart';
import 'celebration_screen.dart';

/// Tablero de Lotto.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.list,
    required this.letterCase,
    required this.difficulty,
  });

  final LottoList list;
  final LetterCase letterCase;

  /// Nivel de dificultad elegido antes de empezar a jugar.
  final Difficulty difficulty;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameController _controller;
  bool _navigatedToCelebration = false;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      list: widget.list,
      letterCase: widget.letterCase,
      difficulty: widget.difficulty,
      onFinish: _onFinish,
    );
    _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onFinish(int seconds, int chipCount) async {
    if (!mounted || _navigatedToCelebration) return;
    _navigatedToCelebration = true;

    final historyProvider = context.read<HistoryProvider>();
    await historyProvider.addEntry(
      GameHistory(
        listId: widget.list.id ?? 0,
        listName: widget.list.name,
        playedAt: DateTime.now(),
        letterCase: widget.letterCase.label,
        difficulty: widget.difficulty.id,
        seconds: seconds,
        chipCount: chipCount,
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => CelebrationScreen(
          list: widget.list,
          letterCase: widget.letterCase,
          difficulty: widget.difficulty,
          seconds: seconds,
          chipCount: chipCount,
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Seguro que quieres salir?'),
        content: const Text('La partida en curso se perderá.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Seguir jugando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Salir',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (shouldExit == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = widget.list.type.hasImages;
    final difficulty = widget.difficulty;
    final columns = difficulty.columns;
    final rows = difficulty.rows;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final targets = _controller.targets;
            final tray = _controller.tray;
            final traySize = _controller.traySize;

            return Column(
              children: <Widget>[
                _TopBar(
                  currentRound: _controller.currentRoundDisplay,
                  roundCount: _controller.roundCount,
                  matchedTotal: _controller.matchedTotal,
                  totalChips: _controller.totalChips,
                  elapsedSeconds: _controller.elapsedSeconds,
                  difficulty: difficulty,
                  onExit: _confirmExit,
                ),
                // Zona Central / Superior: tablero de destino (FILAS x COLUMNAS).
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Column(
                      children: <Widget>[
                        for (var r = 0; r < rows; r++)
                          Expanded(
                            child: Row(
                              children: <Widget>[
                                for (var c = 0; c < columns; c++)
                                  _BoardCell(
                                    index: r * columns + c,
                                    targets: targets,
                                    letterCase: widget.letterCase,
                                    hasImages: hasImages,
                                    controller: _controller,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                // Zona Inferior: bandeja de fichas.
                Container(
                  height: 150,
                  margin: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.skyBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(kBorderRadius),
                    border: Border.all(
                        color: AppColors.skyBlue.withValues(alpha: 0.35),
                        width: 1.5),
                  ),
                  // Huecos de ancho 1/columnas; las fichas no cambian de sitio.
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final slotWidth =
                          constraints.maxWidth / traySize; // 1/columnas
                      return Row(
                        children: <Widget>[
                          for (var i = 0; i < tray.length; i++)
                            SizedBox(
                              key: ValueKey<String>('tray_slot_$i'),
                              width: slotWidth,
                              child: tray[i] == null
                                  ? const SizedBox.shrink()
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Center(
                                        child: DraggableChip(
                                          key: ValueKey<String>(
                                              'chip_${tray[i]!.matchKey}'),
                                          item: tray[i]!,
                                          letterCase: widget.letterCase,
                                          onWrongDrop: _controller.onWrongDrop,
                                        ),
                                      ),
                                    ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Casilla del tablero; si no hay tarjeta en [index], queda vacía (hueco).
class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.index,
    required this.targets,
    required this.letterCase,
    required this.hasImages,
    required this.controller,
  });

  final int index;
  final List<Item> targets;
  final LetterCase letterCase;
  final bool hasImages;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    if (index >= targets.length) {
      // Hueco vacío para completar la rejilla FILAS x COLUMNAS.
      return const Expanded(
        child: Padding(
          padding: EdgeInsets.all(6),
          child: SizedBox.shrink(),
        ),
      );
    }

    final target = targets[index];
    return Expanded(
      child: TargetSlot(
        key: ValueKey<String>('target_${target.matchKey}'),
        item: target,
        letterCase: letterCase,
        hasImages: hasImages,
        matched: controller.isMatched(target),
        justMatched: controller.isJustMatched(target),
        acceptCheck: (chip) => controller.canAccept(chip, target),
        onAccept: (chip, targetItem) =>
            controller.onCorrectDrop(chip, targetItem),
        onWrongDrop: controller.onWrongDrop,
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.currentRound,
    required this.roundCount,
    required this.matchedTotal,
    required this.totalChips,
    required this.elapsedSeconds,
    required this.difficulty,
    required this.onExit,
  });

  final int currentRound;
  final int roundCount;
  final int matchedTotal;
  final int totalChips;
  final int elapsedSeconds;
  final Difficulty difficulty;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final progress = totalChips == 0 ? 0.0 : matchedTotal / totalChips;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: AppColors.paper,
      child: Row(
        children: <Widget>[
          // Botón de salir con confirmación breve.
          TextButton.icon(
            onPressed: onExit,
            icon: const Icon(Icons.close, size: 22, color: AppColors.inkSoft),
            label: const Text('Salir',
                style: TextStyle(
                    color: AppColors.inkSoft, fontWeight: FontWeight.w700)),
            style: TextButton.styleFrom(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
          const SizedBox(width: 12),
          // Nivel de dificultad de la partida.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(difficulty.emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  difficulty.label,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: AppColors.ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  'Pantalla $currentRound de $roundCount',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppColors.ink),
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: AppColors.line,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.mint),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Temporizador en una esquina.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(Icons.timer_outlined,
                    size: 20, color: AppColors.inkSoft),
                const SizedBox(width: 6),
                Text(
                  formatTime(elapsedSeconds),
                  style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: AppColors.ink),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
