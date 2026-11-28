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

import '../models/list_type.dart';
import '../models/lotto_list.dart';
import '../theme/app_theme.dart';

/// Tarjeta grande y visual de una lista guardada.
class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.list,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final LottoList list;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.white,
          borderRadius: BorderRadius.circular(kBorderRadius),
          border: Border.all(
              color: selected ? color.withValues(alpha: 1) : AppColors.line,
              width: selected ? 3.5 : 1.5),
          boxShadow: subtleShadow(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.white : color,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                      child: Text(list.type.emoji,
                          style: const TextStyle(fontSize: 22))),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    list.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: AppColors.ink),
                  ),
                ),
                if (selected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                        color: AppColors.success, shape: BoxShape.circle),
                    child:
                        const Icon(Icons.check, color: Colors.white, size: 20),
                  ),
              ],
            ),
            const Spacer(),
            Text(list.type.label,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSoft)),
            const SizedBox(height: 4),
            Text(
              '${list.itemCount} ${list.itemCount == 1 ? "ficha" : "fichas"}',
              style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.inkSoft,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
