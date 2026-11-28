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

import '../models/item.dart';
import '../models/letter_case.dart';
import '../theme/app_theme.dart';
import 'word_text.dart';

/// Ficha arrastrable de la bandeja inferior.
///
/// - En modo sílaba/palabra muestra el texto (idéntico a su casilla).
/// - En modo "palabras con dibujos" muestra la palabra escrita.
/// - La tarjeta arrastrada conserva aproximadamente el mismo tamaño que la original.
/// - La tarjeta arrastrada queda centrada en la posición de toque/arrastre.
/// - Si se suelta en una casilla incorrecta, regresa suavemente a su sitio
///   y suena un efecto de error.
class DraggableChip extends StatefulWidget {
  const DraggableChip({
    super.key,
    required this.item,
    required this.letterCase,
    required this.onWrongDrop,
    this.childWhenDraggingOpacity = 0.25,
  });

  final Item item;
  final LetterCase letterCase;
  final VoidCallback onWrongDrop;
  final double childWhenDraggingOpacity;

  @override
  State<DraggableChip> createState() => _DraggableChipState();
}

class _DraggableChipState extends State<DraggableChip> {
  /// Clave para medir el tamaño real renderizado de la ficha original.
  final GlobalKey _chipKey = GlobalKey();

  /// Tamaño renderizado de la ficha original.
  Size _size = Size.zero;

  @override
  void initState() {
    super.initState();
    // Medir una sola vez tras el primer frame (nunca durante un arrastre).
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  Widget build(BuildContext context) {
    final chip = _ChipVisual(
        key: _chipKey, item: widget.item, letterCase: widget.letterCase);

    // Feedback con el mismo tamaño que la original.
    final feedback = _size == Size.zero
        ? _ChipVisual(
            item: widget.item, letterCase: widget.letterCase, elevated: true)
        : SizedBox(
            width: _size.width,
            height: _size.height,
            child: _ChipVisual(
                item: widget.item,
                letterCase: widget.letterCase,
                elevated: true),
          );

    return Draggable<Item>(
      data: widget.item,
      feedback: Material(color: Colors.transparent, child: feedback),
      // Tarjeta arrastrada centrada en la posición de toque/arrastre.
      dragAnchorStrategy: _centeredDragAnchorStrategy,
      childWhenDragging:
          Opacity(opacity: widget.childWhenDraggingOpacity, child: chip),
      onDraggableCanceled: (velocity, offset) {
        // No se soltó sobre la casilla correcta: sonido suave de error.
        // Flutter anima el regreso suave a la posición original.
        widget.onWrongDrop();
      },
      // Área de agarre amplia para dedos pequeños.
      maxSimultaneousDrags: 1,
      child: chip,
    );
  }

  void _measure() {
    if (!mounted) return;
    final renderObject = _chipKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox) {
      final size = renderObject.size;
      if (size != _size && size.width > 0 && size.height > 0) {
        setState(() => _size = size);
      }
    }
  }

  /// Coloca la tarjeta arrastrada centrada en la posición de toque/arrastre,
  /// con el ancla en el centro de la tarjeta (que tiene el mismo tamaño).
  Offset _centeredDragAnchorStrategy(
      Draggable<dynamic> draggable, BuildContext context, Offset position) {
    return Offset(_size.width / 2, _size.height / 2);
  }
}

class _ChipVisual extends StatelessWidget {
  const _ChipVisual(
      {super.key,
      required this.item,
      required this.letterCase,
      this.elevated = false});

  final Item item;
  final LetterCase letterCase;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.pastelYellow,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(
            color: AppColors.skyBlue.withValues(alpha: 0.6), width: 2),
        boxShadow: subtleShadow(
            opacity: elevated ? 0.18 : 0.08, blur: elevated ? 18 : 12),
      ),
      child: Center(
        child: WordText(item.text, letterCase: letterCase, fontSize: 30),
      ),
    );
  }
}
