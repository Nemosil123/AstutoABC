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
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../models/list_type.dart';
import '../models/lotto_list.dart';
import '../providers/lists_provider.dart';
import '../theme/app_theme.dart';
import '../utils/image_store.dart';
import '../utils/list_parser.dart';
import '../widgets/big_button.dart';
import 'auto_generator_screen.dart';

/// Crear una lista nueva o editar una existente.
class ListEditorScreen extends StatefulWidget {
  const ListEditorScreen({super.key, this.existing});

  final LottoList? existing;

  @override
  State<ListEditorScreen> createState() => _ListEditorScreenState();
}

class _ItemEdit {
  _ItemEdit({String text = '', this.imagePath})
      : controller = TextEditingController(text: text);

  final TextEditingController controller;
  String? imagePath;

  void dispose() => controller.dispose();
}

class _ListEditorScreenState extends State<ListEditorScreen> {
  late final TextEditingController _nameController;
  late ListType _type;
  late bool _hasImages;
  final List<_ItemEdit> _drafts = <_ItemEdit>[];
  ScaffoldMessengerState? _messenger;
  bool _saving = false;

  final ImagePicker _picker = ImagePicker();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _messenger = ScaffoldMessenger.maybeOf(context);
    });
    final existing = widget.existing;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _type = existing?.type ?? ListType.palabras;
    _hasImages = _type.hasImages;

    if (existing != null) {
      for (final item in existing.items) {
        _drafts.add(_ItemEdit(text: item.text, imagePath: item.imagePath));
      }
    }
    if (_drafts.isEmpty) _drafts.add(_ItemEdit());
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _setHasImages(bool value) {
    setState(() {
      _hasImages = value;
      if (value) {
        _type = ListType.palabrasConDibujos;
      } else {
        // volver a texto sin imagen
        _type =
            _type == ListType.silabas ? ListType.silabas : ListType.palabras;
      }
    });
  }

  void _setTextType(ListType type) => setState(() => _type = type);

  void _addRow() => setState(() => _drafts.add(_ItemEdit()));

  void _removeRow(int index) {
    setState(() {
      _drafts.removeAt(index).dispose();
      if (_drafts.isEmpty) _drafts.add(_ItemEdit());
    });
  }

  Future<void> _pickImage(_ItemEdit draft) async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      setState(() => draft.imagePath = picked.path);
    } catch (_) {
      _showMessage('No se pudo elegir la imagen.');
    }
  }

  void _openGenerator() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(kBorderRadius))),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: 18 + MediaQuery.of(sheetContext).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('Crear palabras automáticamente',
                    style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AppColors.ink)),
                const SizedBox(height: 14),
                AutoGeneratorPanel(
                  applyLabel: 'Rellenar la lista',
                  onApply: (items, suggestedType) {
                    Navigator.of(sheetContext).pop();
                    _applyGenerated(items, suggestedType);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Abre un diálogo para pegar una lista de palabras o sílabas separadas por comas.
  Future<void> _openLoadDialog() async {
    final pasted = await showDialog<String>(
      context: context,
      builder: (dialogContext) =>
          _LoadListDialog(isSyllables: _type == ListType.silabas),
    );
    if (pasted == null) return; // cancelado
    _addFromCommaSeparated(pasted);
  }

  /// Añade a la lista los elementos pegados, separados por comas.
  void _addFromCommaSeparated(String input) {
    final parsed = parseCommaSeparatedList(input);
    if (parsed.isEmpty) {
      _showMessage('No se ha encontrado ninguna palabra o sílaba.');
      return;
    }

    setState(() {
      // Quita los huecos vacíos para no dejar filas sin contenido.
      final empties = _drafts
          .where((d) =>
              d.controller.text.trim().isEmpty &&
              (d.imagePath == null || d.imagePath!.isEmpty))
          .toList();
      for (final d in empties) {
        _drafts.remove(d);
        d.dispose();
      }
      // Añade los elementos cargados al final de la lista.
      for (final text in parsed) {
        _drafts.add(_ItemEdit(text: text));
      }
    });

    _showMessage(
        'Se han añadido ${parsed.length} ${parsed.length == 1 ? "elemento" : "elementos"}.');
  }

  void _applyGenerated(List<String> generated, ListType suggestedType) {
    setState(() {
      for (final d in _drafts) {
        d.dispose();
      }
      _drafts
        ..clear()
        ..addAll(generated.map((t) => _ItemEdit(text: t)).toList());
      if (_drafts.isEmpty) _drafts.add(_ItemEdit());
      _hasImages = false;
      _type = suggestedType;
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    _messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final provider = context.read<ListsProvider>();
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Ponle un nombre a la lista.');
      return;
    }

    setState(() => _saving = true);

    final items = <Item>[];
    for (final draft in _drafts) {
      final text = draft.controller.text.trim();
      if (text.isEmpty) continue;

      String? imagePath;
      if (_type.hasImages) {
        if (draft.imagePath == null || draft.imagePath!.isEmpty) {
          setState(() => _saving = false);
          _showMessage('A la palabra "$text" le falta el dibujo.');
          return;
        }
        try {
          imagePath = await ImageStore.copyImageToInternal(draft.imagePath!);
        } catch (_) {
          setState(() => _saving = false);
          _showMessage('No se pudo guardar una de las imágenes.');
          return;
        }
      }

      items.add(Item(
          listId: widget.existing?.id ?? 0,
          position: items.length,
          text: text,
          imagePath: imagePath));
    }

    if (items.isEmpty) {
      setState(() => _saving = false);
      if (!mounted) return;
      _showMessage(
          'Añade al menos una ficha.'); // ignore: use_build_context_synchronously
      return;
    }

    if (!mounted) return;
    if (_isEditing) {
      await provider.updateList(
          id: widget.existing!.id!, name: name, type: _type, items: items);
    } else {
      await provider.createList(name: name, type: _type, items: items);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(_isEditing ? 'Editar lista' : 'Crear lista nueva')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Nombre
              const Text('Nombre de la lista',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.ink)),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                    hintText: 'Ej. Animales de la granja',
                    prefixIcon: Icon(Icons.edit_outlined)),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),

              // Tipo de lista
              const Text('¿Qué contiene la lista?',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: AppColors.ink)),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _TypeOption(
                      title: 'Solo sílabas o palabras',
                      emoji: '🔤',
                      selected: !_hasImages,
                      onTap: () => _setHasImages(false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TypeOption(
                      title: 'Palabras con imágenes',
                      emoji: '🖼️',
                      selected: _hasImages,
                      onTap: () => _setHasImages(true),
                    ),
                  ),
                ],
              ),

              // Sub-choice: sílabas vs palabras (texto)
              if (!_hasImages) ...<Widget>[
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                        child: _SubTypeButton(
                            label: 'Sílabas',
                            selected: _type == ListType.silabas,
                            onTap: () => _setTextType(ListType.silabas))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _SubTypeButton(
                            label: 'Palabras',
                            selected: _type == ListType.palabras,
                            onTap: () => _setTextType(ListType.palabras))),
                  ],
                ),
              ],

              // Cargar lista pegada (sílabas o palabras separadas por comas)
              if (!_hasImages) ...<Widget>[
                const SizedBox(height: 12),
                BigButton(
                  label: 'Cargar lista',
                  icon: Icons.content_paste,
                  color: AppColors.skyBlue,
                  expanded: true,
                  onPressed: _openLoadDialog,
                ),
              ],

              // Generador automático (solo listas de texto)
              if (!_hasImages) ...<Widget>[
                const SizedBox(height: 12),
                BigButton(
                  label: 'Crear palabras automáticamente',
                  icon: Icons.auto_awesome,
                  color: AppColors.pastelYellow,
                  expanded: true,
                  onPressed: _openGenerator,
                ),
              ],

              const SizedBox(height: 20),
              Row(
                children: <Widget>[
                  const Expanded(
                      child: Text('Fichas',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: AppColors.ink))),
                  BigButton(
                      label: 'Añadir',
                      icon: Icons.add,
                      color: AppColors.skyBlue,
                      fontSize: 15,
                      onPressed: _addRow),
                ],
              ),
              const SizedBox(height: 10),

              // Elementos
              for (var i = 0; i < _drafts.length; i++)
                _ItemRow(
                  key: ValueKey<_ItemEdit>(_drafts[i]),
                  draft: _drafts[i],
                  hasImages: _type.hasImages,
                  canRemove: true,
                  onRemove: () => _removeRow(i),
                  onPickImage: () => _pickImage(_drafts[i]),
                ),

              const SizedBox(height: 20),
              BigButton(
                label: 'Guardar lista',
                icon: Icons.save_outlined,
                color: AppColors.mint,
                fontSize: 22,
                expanded: true,
                onPressed: _saving ? null : _save,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption(
      {required this.title,
      required this.emoji,
      required this.selected,
      required this.onTap});

  final String title;
  final String emoji;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? AppColors.skyBlue : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? AppColors.skyBlue : AppColors.line,
              width: selected ? 3 : 1.5),
        ),
        child: Column(
          children: <Widget>[
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }
}

/// Diálogo para pegar una lista de palabras o sílabas separadas por comas.
class _LoadListDialog extends StatefulWidget {
  const _LoadListDialog({required this.isSyllables});

  final bool isSyllables;

  @override
  State<_LoadListDialog> createState() => _LoadListDialogState();
}

class _LoadListDialogState extends State<_LoadListDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noun = widget.isSyllables ? 'sílabas' : 'palabras';
    return AlertDialog(
      title: const Text('Cargar lista'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Pega la lista de $noun separadas por comas.',
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          Text(
            widget.isSyllables
                ? 'Ej.: ma, me, mi, mo, mu'
                : 'Ej.: gato, perro, vaca, casa',
            style: const TextStyle(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 6,
            minLines: 3,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: widget.isSyllables
                  ? 'ma, me, mi, mo, mu...'
                  : 'gato, perro, vaca...',
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Procesar',
              style: TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }
}

class _SubTypeButton extends StatelessWidget {
  const _SubTypeButton(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.mint : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? AppColors.mint : AppColors.line,
              width: selected ? 3 : 1.5),
        ),
        child: Center(
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.ink))),
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    super.key,
    required this.draft,
    required this.hasImages,
    required this.canRemove,
    required this.onRemove,
    required this.onPickImage,
  });

  final _ItemEdit draft;
  final bool hasImages;
  final bool canRemove;
  final VoidCallback onRemove;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    final imagePath = draft.imagePath;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line, width: 1.5),
      ),
      child: Row(
        children: <Widget>[
          if (hasImages) ...<Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: imagePath != null && imagePath.isNotEmpty
                  ? ImageStore.imageWidget(imagePath)
                  : const Center(
                      child: Icon(Icons.add_photo_alternate_outlined,
                          color: AppColors.inkSoft)),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: TextField(
              controller: draft.controller,
              decoration: InputDecoration(
                  hintText: hasImages ? 'Palabra' : 'Sílaba o palabra'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (hasImages) ...<Widget>[
            const SizedBox(width: 10),
            BigButton(
                label: 'Elegir dibujo',
                icon: Icons.image_outlined,
                color: AppColors.pastelYellow,
                fontSize: 14,
                onPressed: onPickImage),
          ],
          const SizedBox(width: 8),
          if (canRemove)
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.coral, size: 26),
              tooltip: 'Quitar',
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}
