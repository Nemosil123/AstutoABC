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
import '../utils/image_store.dart';
import 'word_text.dart';

/// Casilla del tablero de destino.
///
/// Área de detección amplia pensada para dedos de niños pequeños.
/// Cuando la ficha se coloca correctamente, destella en verde con un check.
class TargetSlot extends StatefulWidget {
  const TargetSlot({
    super.key,
    required this.item,
    required this.letterCase,
    required this.hasImages,
    required this.matched,
    required this.justMatched,
    required this.onAccept,
    required this.onWrongDrop,
    this.acceptCheck,
  });

  final Item item;
  final LetterCase letterCase;

  /// En modo "palabras con dibujos", la casilla muestra la imagen.
  final bool hasImages;

  final bool matched;
  final bool justMatched;

  /// Se llama al soltar la ficha correcta sobre esta casilla.
  final void Function(Item chip, Item target) onAccept;

  /// Se llama al soltar una ficha incorrecta sobre esta casilla.
  final VoidCallback onWrongDrop;

  /// Validación extra para aceptar una ficha.
  final bool Function(Item chip)? acceptCheck;

  @override
  State<TargetSlot> createState() => _TargetSlotState();
}

class _TargetSlotState extends State<TargetSlot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  @override
  void didUpdateWidget(covariant TargetSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.justMatched && !oldWidget.justMatched) {
      _flash.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  bool _willAccept(Item? chip) {
    if (chip == null) return false;
    if (widget.matched) return false;
    if (chip.matchKey != widget.item.matchKey) return false;
    return widget.acceptCheck?.call(chip) ?? true;
  }

  @override
  Widget build(BuildContext context) {
    final matched = widget.matched;
    final accentColor = matched ? AppColors.success : AppColors.line;

    Widget content;
    if (widget.hasImages && widget.item.hasImage) {
      content = Padding(
        padding: const EdgeInsets.all(8),
        child:
            ImageStore.imageWidget(widget.item.imagePath!, fit: BoxFit.contain),
      );
    } else {
      content = Padding(
        padding: const EdgeInsets.all(10),
        child: WordText(
          widget.item.text,
          letterCase: widget.letterCase,
          fontSize: 34,
        ),
      );
    }

    // Casilla base.
    Widget slot = Container(
      decoration: BoxDecoration(
        color: matched
            ? AppColors.success.withValues(alpha: 0.18)
            : AppColors.white,
        borderRadius: BorderRadius.circular(kBorderRadius),
        border: Border.all(color: accentColor, width: 2.5),
        boxShadow: subtleShadow(opacity: 0.06),
      ),
      child: Stack(
        children: <Widget>[
          Positioned.fill(child: content),
          if (matched)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 22),
              ),
            ),
        ],
      ),
    );

    // Destello verde al acertar.
    slot = AnimatedBuilder(
      animation: _flash,
      builder: (context, child) {
        final t = _flash.value;
        final pulse = t == 0 ? 0.0 : (t < 0.5 ? t * 2 : (1 - t) * 2);
        return Stack(
          children: <Widget>[
            child!,
            if (pulse > 0)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.35 * pulse),
                      borderRadius: BorderRadius.circular(kBorderRadius),
                    ),
                    child: Center(
                      child: Opacity(
                        opacity: pulse,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(Icons.check_circle,
                                  color: Colors.white, size: 26),
                              SizedBox(width: 6),
                              Text('¡OK!',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: slot,
    );

    // DragTarget con área amplia.
    return DragTarget<Item>(
      // En modo imagen, la casilla muestra la imagen; la ficha es la palabra.
      onWillAcceptWithDetails: (details) => _willAccept(details.data),
      onAcceptWithDetails: (details) {
        widget.onAccept(details.data, widget.item);
      },
      builder: (context, candidateData, rejectedData) {
        return Padding(
          // Margen que amplía el área de detección sin agrandar la casilla visual.
          padding: const EdgeInsets.all(6),
          child: slot,
        );
      },
    );
  }
}
