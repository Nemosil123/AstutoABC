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

import '../models/item.dart';
import '../models/list_type.dart';
import '../providers/lists_provider.dart';
import '../theme/app_theme.dart';
import '../utils/syllable_generator.dart';
import '../widgets/big_button.dart';

/// Pestaña B de la Zona de Padres: Generador automático de sílabas y palabras.
class AutoGeneratorTab extends StatefulWidget {
  const AutoGeneratorTab({super.key});

  @override
  State<AutoGeneratorTab> createState() => _AutoGeneratorTabState();
}

class _AutoGeneratorTabState extends State<AutoGeneratorTab> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Palabras inventadas');
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save(List<String> items, ListType type) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Ponle un nombre a la lista.');
      return;
    }
    if (items.isEmpty) {
      _showMessage('Genera alguna palabra antes de guardar.');
      return;
    }
    setState(() => _saving = true);
    final provider = context.read<ListsProvider>();
    await provider.createList(
      name: name,
      type: type,
      items: <Item>[
        for (var i = 0; i < items.length; i++)
          Item(listId: 0, position: i, text: items[i]),
      ],
    );
    if (!mounted) return;
    setState(() => _saving = false);
    _showMessage('¡Lista guardada! Ya está en "Mis Listas".');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.pastelYellow.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16)),
              child: const Row(
                children: <Widget>[
                  Text('🪄', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Generador automático de sílabas y palabras.\nMarca qué consonantes y vocales quieres trabajar.',
                      style: TextStyle(
                          color: AppColors.ink, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                  labelText: 'Nombre de la lista',
                  prefixIcon: Icon(Icons.edit_outlined)),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            AutoGeneratorPanel(
              applyLabel: 'Guardar lista',
              onApply: (items, type) => _save(items, type),
            ),
            if (_saving)
              const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator())),
          ],
        ),
      ),
    );
  }
}

/// Panel reutilizable del generador automático.
///
/// Se puede usar dentro de la creación de listas o como pestaña propia.
class AutoGeneratorPanel extends StatefulWidget {
  const AutoGeneratorPanel({
    super.key,
    required this.onApply,
    this.applyLabel = 'Usar estas',
  });

  final void Function(List<String> items, ListType suggestedType) onApply;
  final String applyLabel;

  @override
  State<AutoGeneratorPanel> createState() => _AutoGeneratorPanelState();
}

class _AutoGeneratorPanelState extends State<AutoGeneratorPanel> {
  final Set<String> _consonants =
      Set<String>.from(SyllableGenerator.defaultConsonants);
  final Set<String> _vowels =
      Set<String>.from(SyllableGenerator.availableVowels);
  GeneratorMode _mode = GeneratorMode.syllables;
  int _wordCount = 20;
  int _syllableLength = 2;
  int _wordLength = 4;
  bool _pseudoSyllables = false;

  List<String> _result = <String>[];

  void _generate() {
    setState(() {
      if (_mode == GeneratorMode.syllables) {
        _result = SyllableGenerator.generateSyllables(
          consonants: _consonants,
          vowels: _vowels,
          syllableLength: _syllableLength,
          pseudoSyllables: _pseudoSyllables,
        );
      } else {
        _result = SyllableGenerator.generatePseudoWords(
          consonants: _consonants,
          vowels: _vowels,
          count: _wordCount,
          wordLength: _wordLength,
          pseudoSyllables: _pseudoSyllables,
        );
      }
    });
  }

  void _remove(int index) {
    setState(() => _result = List<String>.from(_result)..removeAt(index));
  }

  ListType get _suggestedType =>
      _mode == GeneratorMode.syllables ? ListType.silabas : ListType.palabras;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // ¿Qué generar?
        const Text('¿Qué generar?',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.ink)),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            Expanded(
                child: _ModeButton(
                    label: GeneratorMode.syllables.label,
                    selected: _mode == GeneratorMode.syllables,
                    onTap: () =>
                        setState(() => _mode = GeneratorMode.syllables))),
            const SizedBox(width: 10),
            Expanded(
                child: _ModeButton(
                    label: GeneratorMode.pseudoWords.label,
                    selected: _mode == GeneratorMode.pseudoWords,
                    onTap: () =>
                        setState(() => _mode = GeneratorMode.pseudoWords))),
          ],
        ),
        const SizedBox(height: 18),

        // Consonantes
        const Text('Consonantes',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.ink)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final c in SyllableGenerator.availableConsonants)
              _CheckChip(
                label: c,
                selected: _consonants.contains(c),
                onChanged: (v) => setState(() {
                  v ? _consonants.add(c) : _consonants.remove(c);
                }),
              ),
          ],
        ),
        const SizedBox(height: 18),

        // Vocales
        const Text('Vocales',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.ink)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final v in SyllableGenerator.availableVowels)
              _CheckChip(
                label: v,
                selected: _vowels.contains(v),
                onChanged: (value) => setState(() {
                  value ? _vowels.add(v) : _vowels.remove(v);
                }),
              ),
          ],
        ),
        const SizedBox(height: 18),

        // Número de letras de la sílaba (2 o 3).
        if (_mode == GeneratorMode.syllables) ...<Widget>[
          const Text('¿Cuántas letras por sílaba?',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.ink)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _CountButton(
                  label: '2',
                  selected: _syllableLength == 2,
                  onTap: () => setState(() => _syllableLength = 2)),
              const SizedBox(width: 10),
              _CountButton(
                  label: '3',
                  selected: _syllableLength == 3,
                  onTap: () => setState(() => _syllableLength = 3)),
            ],
          ),
          const SizedBox(height: 18),
        ],

        // Pseudosilabas: la vocal puede ir al principio o al final, al azar.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line, width: 1.5),
          ),
          child: SwitchListTile.adaptive(
            value: _pseudoSyllables,
            onChanged: (v) => setState(() => _pseudoSyllables = v),
            title: const Text('Pseudosilabas',
                style: TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.ink)),
            subtitle: const Text(
                'La vocal puede ir al principio o al final, al azar (MA o AM, PE o EP...)'),
            secondary: const Text('🔀', style: TextStyle(fontSize: 22)),
          ),
        ),
        const SizedBox(height: 18),

        // Número de letras de las pseudopalabras (máximo 10)
        if (_mode == GeneratorMode.pseudoWords) ...<Widget>[
          const Text('¿Cuántas letras tendrán? (máximo 10)',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.ink)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (var n = 2; n <= SyllableGenerator.maxWordLength; n++)
                _CountButton(
                    label: '$n',
                    selected: _wordLength == n,
                    onTap: () => setState(() => _wordLength = n)),
            ],
          ),
          const SizedBox(height: 18),
        ],

        // Cuántas pseudopalabras
        if (_mode == GeneratorMode.pseudoWords) ...<Widget>[
          const Text('¿Cuántas pseudopalabras?',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  color: AppColors.ink)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _CountButton(
                  label: '20',
                  selected: _wordCount == 20,
                  onTap: () => setState(() => _wordCount = 20)),
              const SizedBox(width: 10),
              _CountButton(
                  label: '30',
                  selected: _wordCount == 30,
                  onTap: () => setState(() => _wordCount = 30)),
            ],
          ),
          const SizedBox(height: 18),
        ],

        BigButton(
          label: 'Generar',
          icon: Icons.auto_awesome,
          color: AppColors.skyBlue,
          expanded: true,
          onPressed: _consonants.isEmpty || _vowels.isEmpty ? null : _generate,
        ),

        // Resultado editable
        if (_result.isNotEmpty) ...<Widget>[
          const SizedBox(height: 20),
          Row(
            children: <Widget>[
              const Expanded(
                  child: Text('Revisa y quita lo que no quieras',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.ink))),
              Text('${_result.length}',
                  style: const TextStyle(
                      color: AppColors.inkSoft, fontWeight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 320),
            decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line, width: 1.5)),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _result.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  dense: true,
                  title: Text(_result[index],
                      style: const TextStyle(
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                          color: AppColors.ink)),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.coral),
                    tooltip: 'Quitar',
                    onPressed: () => _remove(index),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          BigButton(
            label: widget.applyLabel,
            icon: Icons.check_circle_outline,
            color: AppColors.mint,
            expanded: true,
            onPressed: _result.isEmpty
                ? null
                : () =>
                    widget.onApply(List<String>.from(_result), _suggestedType),
          ),
        ],
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.skyBlue : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? AppColors.skyBlue : AppColors.line,
              width: selected ? 3 : 1.5),
        ),
        child: Center(
            child: Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, color: AppColors.ink))),
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
        decoration: BoxDecoration(
          color: selected ? AppColors.pastelYellow : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? AppColors.pastelYellow : AppColors.line,
              width: selected ? 3 : 1.5),
        ),
        child: Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: AppColors.ink)),
      ),
    );
  }
}

class _CheckChip extends StatelessWidget {
  const _CheckChip(
      {required this.label, required this.selected, required this.onChanged});

  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!selected),
      child: Container(
        width: 52,
        height: 52,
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
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                    color: AppColors.ink))),
      ),
    );
  }
}
