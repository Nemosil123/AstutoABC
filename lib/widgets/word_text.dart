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

/// Texto de sílaba/palabra con la fuente y capitalización elegida para la partida.
class WordText extends StatelessWidget {
  const WordText(
    this.text, {
    super.key,
    required this.letterCase,
    this.fontSize = 32,
    this.color,
    this.fontWeight = FontWeight.w700,
    this.textAlign = TextAlign.center,
    this.maxLines,
  });

  final String text;
  final LetterCase letterCase;
  final double fontSize;
  final Color? color;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(
      letterCase.apply(text),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
      style: TextStyle(
        fontFamily: letterCase.fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color ?? const Color(0xFF4A4A4A),
        height: 1.12,
      ),
    );
  }
}
