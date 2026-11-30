// Astuto ABC - Aplicación educativa de lectoescritura
// Copyright (C) 2026 Jorge Maganto
//
// Este programa es software libre: puedes redistribuirlo y/o modificarlo
// bajo los términos de la Licencia Pública General de GNU publicada por
// la Free Software Foundation, versión 3 de la Licencia.
//
// Este programa se distribuye con la esperanza de que sea útil,
// pero SIN NINGUNA GARANTÍA. Consulta la Licencia Pública General de GNU
// para más detalles (archivo LICENSE incluido con este programa).

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/history_provider.dart';
import 'providers/lists_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// Raíz de la aplicación.
class AstutoApp extends StatelessWidget {
  const AstutoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<ListsProvider>(
            create: (_) => ListsProvider()..loadLists()),
        ChangeNotifierProvider<HistoryProvider>(
            create: (_) => HistoryProvider()..loadHistory()),
      ],
      child: MaterialApp(
        title: 'Astuto ABC',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
