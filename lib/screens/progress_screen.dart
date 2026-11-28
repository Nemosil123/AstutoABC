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
import '../providers/history_provider.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';
import '../widgets/big_button.dart';

/// Progreso del peque: histórico de tiempos agrupado por lista,
/// con medalla de récord (mejor tiempo) por lista.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HistoryProvider>();
    final grouped = provider.groupedByList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Text('🏆', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Progreso del peque',
                      style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                          color: AppColors.ink)),
                ),
                if (provider.history.isNotEmpty)
                  BigButton(
                    label: 'Borrar historial',
                    icon: Icons.delete_sweep_outlined,
                    color: AppColors.coral,
                    fontSize: 15,
                    onPressed: () => _confirmClear(context, provider),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Text(
                'Ordenado por lista, nivel de dificultad y fecha y hora.',
                style: TextStyle(
                    color: AppColors.inkSoft, fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: provider.history.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Todavía no hay partidas.\n¡Completa una lista y verás aquí el tiempo!',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: AppColors.inkSoft, fontSize: 16),
                        ),
                      ),
                    )
                  : ListView(
                      children: <Widget>[
                        for (final entry in grouped.entries)
                          _ListGroup(
                              listName: entry.key,
                              entries: entry.value,
                              bestTime:
                                  provider.bestTimeForListName(entry.key)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(
      BuildContext context, HistoryProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar todo el historial?'),
        content: const Text(
            'Se eliminarán todos los tiempos guardados. No se puede deshacer.'),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Borrar',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
    if (confirm == true) await provider.clearHistory();
  }
}

class _ListGroup extends StatelessWidget {
  const _ListGroup(
      {required this.listName, required this.entries, required this.bestTime});

  final String listName;
  final List<GameHistory> entries;
  final int? bestTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: AppColors.line, width: 1.5),
        boxShadow: subtleShadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.skyBlue.withValues(alpha: 0.22),
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(kBorderRadius)),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(listName,
                      style: const TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color: AppColors.ink)),
                ),
                if (bestTime != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: AppColors.pastelYellow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.line)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Text('🏅', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: 5),
                        Text('Récord ${formatTime(bestTime!)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: AppColors.ink)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < entries.length; i++)
            _HistoryRow(
                entry: entries[i],
                isBest: bestTime != null && entries[i].seconds == bestTime),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.entry, required this.isBest});

  final GameHistory entry;
  final bool isBest;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
            top: BorderSide(color: AppColors.line.withValues(alpha: 0.7))),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
              flex: 3,
              child: Text(formatDateTime(entry.playedAt),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: AppColors.ink))),
          Expanded(
              flex: 2,
              child: _DifficultyChip(
                  difficulty: DifficultyX.fromId(entry.difficulty))),
          Expanded(
              flex: 3,
              child: Text(entry.letterCase,
                  style: const TextStyle(
                      color: AppColors.inkSoft, fontWeight: FontWeight.w600))),
          Expanded(
            flex: 2,
            child: Row(
              children: <Widget>[
                if (isBest)
                  const Padding(
                      padding: EdgeInsets.only(right: 6),
                      child: Text('🏅', style: TextStyle(fontSize: 16))),
                Text(formatTime(entry.seconds),
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: isBest ? AppColors.successInk : AppColors.ink)),
              ],
            ),
          ),
          SizedBox(
            width: 90,
            child: Text('${entry.chipCount} fichas',
                style: const TextStyle(color: AppColors.inkSoft, fontSize: 13),
                textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.skyBlue.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(difficulty.emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${difficulty.label} ${difficulty.gridLabel}',
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  color: AppColors.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
