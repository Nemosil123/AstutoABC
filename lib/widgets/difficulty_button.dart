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

import '../models/difficulty.dart';
import '../theme/app_theme.dart';

/// Botón grande visual para elegir el nivel de dificultad antes de jugar.
class DifficultyButton extends StatelessWidget {
  const DifficultyButton({
    super.key,
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final Difficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (difficulty) {
      Difficulty.piedra => AppColors.inkSoft,
      Difficulty.bronce => AppColors.coral,
      Difficulty.plata => AppColors.skyBlue,
      Difficulty.oro => AppColors.pastelYellow,
    };

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.22) : AppColors.white,
          borderRadius: BorderRadius.circular(kBorderRadius),
          border: Border.all(
              color: selected ? color : AppColors.line,
              width: selected ? 3 : 1.5),
          boxShadow: subtleShadow(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(difficulty.emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(height: 4),
            Text(
              difficulty.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.ink),
            ),
            Text(
              '${difficulty.gridLabel} · ${difficulty.cardsPerScreen} cartas',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
