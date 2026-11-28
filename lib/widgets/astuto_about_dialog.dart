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

import '../legal/app_license.dart';
import '../theme/app_theme.dart';

/// Muestra la información legal de **Astuto ABC**.
Future<void> showAstutoAboutDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext context) => const AstutoAboutDialog(),
  );
}

/// Diálogo "Acerca de..." con autoría y licencia GNU GPL v3.
class AstutoAboutDialog extends StatelessWidget {
  const AstutoAboutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: <Widget>[
          Icon(Icons.info_outline, color: AppColors.ink),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              AppLicense.appNameAndVersion,
              style:
                  TextStyle(fontFamily: 'Fredoka', fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: const SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SelectableText(
              AppLicense.author,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            SelectableText(AppLicense.authorEmail),
            SizedBox(height: 16),
            Text(
              AppLicense.licenseType,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 12),
            Text(AppLicense.licenseNotice),
            SizedBox(height: 16),
            Text(
              'Código fuente y más información:',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            SelectableText(AppLicense.repoUrl),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
