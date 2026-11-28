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

import '../theme/app_theme.dart';

/// Acceso discreto a la "Zona de Padres".
///
/// Con un solo toque se accede (no hace falta pulsación larga).
class LongPressParentsButton extends StatelessWidget {
  const LongPressParentsButton({super.key, required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Zona de Padres',
      button: true,
      child: GestureDetector(
        onTap: onUnlock,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.line, width: 1.5),
            boxShadow: subtleShadow(),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.lock_open_outlined,
                  size: 18, color: AppColors.inkSoft),
              SizedBox(width: 8),
              Text(
                'Zona de Padres',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
