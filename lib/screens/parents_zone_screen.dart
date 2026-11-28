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

import '../models/list_type.dart';
import '../providers/lists_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/astuto_about_dialog.dart';
import '../widgets/big_button.dart';
import 'auto_generator_screen.dart';
import 'list_editor_screen.dart';
import 'progress_screen.dart';

/// Zona de Padres: protegida por pulsación larga de 3 segundos.
///
/// 3 secciones claras:
///  A. Mis Listas
///  B. Generador automático de sílabas y palabras
///  C. Progreso del peque
class ParentsZoneScreen extends StatelessWidget {
  const ParentsZoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Zona de Padres'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
          actions: <Widget>[
            TextButton.icon(
              icon: const Icon(Icons.info_outline),
              label: const Text('Acerca de...'),
              onPressed: () => showAstutoAboutDialog(context),
            ),
          ],
          bottom: const TabBar(
            isScrollable: false,
            labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            tabs: <Widget>[
              Tab(icon: Icon(Icons.list_alt), text: 'Mis Listas'),
              Tab(
                  icon: Icon(Icons.auto_awesome),
                  text: 'Crear palabras automáticamente'),
              Tab(icon: Icon(Icons.emoji_events), text: 'Progreso del peque'),
            ],
          ),
        ),
        body: const TabBarView(
          children: <Widget>[
            _MisListasTab(),
            AutoGeneratorTab(),
            ProgressScreen(),
          ],
        ),
      ),
    );
  }
}

class _MisListasTab extends StatelessWidget {
  const _MisListasTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ListsProvider>();
    final lists = provider.lists;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            BigButton(
              label: 'Crear lista nueva',
              icon: Icons.add_circle_outline,
              color: AppColors.mint,
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const ListEditorScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: lists.isEmpty
                  ? const Center(
                      child: Text('No hay listas todavía.',
                          style: TextStyle(color: AppColors.inkSoft)))
                  : ListView.separated(
                      itemCount: lists.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final list = lists[index];
                        final color =
                            AppColors.pastels[index % AppColors.pastels.length];
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(kBorderRadius),
                            border:
                                Border.all(color: AppColors.line, width: 1.5),
                            boxShadow: subtleShadow(),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(14)),
                                child: Center(
                                    child: Text(list.type.emoji,
                                        style: const TextStyle(fontSize: 24))),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(list.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontFamily: 'Fredoka',
                                            fontWeight: FontWeight.w700,
                                            fontSize: 18,
                                            color: AppColors.ink)),
                                    const SizedBox(height: 4),
                                    Text(
                                        '${list.type.label} · ${list.itemCount} ${list.itemCount == 1 ? "ficha" : "fichas"}',
                                        style: const TextStyle(
                                            color: AppColors.inkSoft,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              BigButton(
                                label: 'Editar',
                                icon: Icons.edit_outlined,
                                color: AppColors.skyBlue,
                                fontSize: 16,
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (_) =>
                                            ListEditorScreen(existing: list)),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              BigButton(
                                label: 'Borrar',
                                icon: Icons.delete_outline,
                                color: AppColors.coral,
                                fontSize: 16,
                                onPressed: () => _confirmDelete(context,
                                    provider, list.id ?? -1, list.name),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, ListsProvider provider, int id, String name) async {
    if (id < 0) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar esta lista?'),
        content: Text(
            'Se borrará "$name" con todas sus fichas. No se puede deshacer.'),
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
    if (confirm == true) {
      await provider.deleteList(id);
    }
  }
}
