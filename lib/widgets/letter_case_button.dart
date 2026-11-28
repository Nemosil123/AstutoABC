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

import '../models/letter_case.dart';
import '../theme/app_theme.dart';

/// Botón grande visual para elegir el tipo de letra de la partida.
class LetterCaseButton extends StatelessWidget {
  const LetterCaseButton({
    super.key,
    required this.letterCase,
    required this.selected,
    required this.onTap,
  });

  final LetterCase letterCase;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = switch (letterCase) {
      LetterCase.upper => AppColors.skyBlue,
      LetterCase.lower => AppColors.mint,
      LetterCase.school => AppColors.coral,
    };

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.white,
          borderRadius: BorderRadius.circular(kBorderRadius),
          border: Border.all(
              color: selected ? color : AppColors.line,
              width: selected ? 3 : 1.5),
          boxShadow: subtleShadow(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              letterCase.sample,
              style: TextStyle(
                fontFamily: letterCase.fontFamily,
                fontSize: 38,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              letterCase.label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.ink),
            ),
            Text(
              letterCase.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            // Muestra adicional con la misma capitalización.
            Text(
              letterCase.apply('aBc'),
              style: TextStyle(
                  fontFamily: letterCase.fontFamily,
                  fontSize: 18,
                  color: AppColors.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}
