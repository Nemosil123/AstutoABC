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

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../models/difficulty.dart';
import '../models/letter_case.dart';
import '../models/lotto_list.dart';
import '../theme/app_theme.dart';
import '../utils/time_format.dart';
import '../widgets/big_button.dart';
import 'game_screen.dart';

/// Pantalla de celebración al completar un nivel.
class CelebrationScreen extends StatefulWidget {
  const CelebrationScreen({
    super.key,
    required this.list,
    required this.letterCase,
    required this.difficulty,
    required this.seconds,
    required this.chipCount,
  });

  final LottoList list;
  final LetterCase letterCase;
  final Difficulty difficulty;
  final int seconds;
  final int chipCount;

  @override
  State<CelebrationScreen> createState() => _CelebrationScreenState();
}

class _CelebrationScreenState extends State<CelebrationScreen> {
  late final ConfettiController _confettiLeft =
      ConfettiController(duration: const Duration(seconds: 4));
  late final ConfettiController _confettiRight =
      ConfettiController(duration: const Duration(seconds: 4));

  @override
  void initState() {
    super.initState();
    _confettiLeft.play();
    _confettiRight.play();
  }

  @override
  void dispose() {
    _confettiLeft.dispose();
    _confettiRight.dispose();
    super.dispose();
  }

  void _playAgain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
            list: widget.list,
            letterCase: widget.letterCase,
            difficulty: widget.difficulty),
      ),
    );
  }

  void _chooseAnotherList() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: Stack(
        children: <Widget>[
          // Confeti / cohetes.
          Align(
            alignment: Alignment.topLeft,
            child: ConfettiWidget(
              confettiController: _confettiLeft,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 20,
              maxBlastForce: 25,
              minBlastForce: 8,
              gravity: 0.15,
              colors: const <Color>[
                AppColors.skyBlue,
                AppColors.mint,
                AppColors.coral,
                AppColors.pastelYellow,
                Colors.white
              ],
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: ConfettiWidget(
              confettiController: _confettiRight,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.06,
              numberOfParticles: 20,
              maxBlastForce: 25,
              minBlastForce: 8,
              gravity: 0.15,
              colors: const <Color>[
                AppColors.skyBlue,
                AppColors.mint,
                AppColors.coral,
                AppColors.pastelYellow,
                Colors.white
              ],
            ),
          ),
          SafeArea(
            child: Center(
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(28),
                constraints: const BoxConstraints(maxWidth: 640),
                decoration: BoxDecoration(
                  color: AppColors.paper,
                  borderRadius: BorderRadius.circular(kBorderRadius + 8),
                  border: Border.all(color: AppColors.line, width: 1.5),
                  boxShadow: subtleShadow(),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('🎉', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    const Text(
                      '¡Lo conseguiste!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontFamily: 'Fredoka',
                          fontWeight: FontWeight.w700,
                          fontSize: 34,
                          color: AppColors.ink),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.list.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.inkSoft),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(widget.difficulty.emoji,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(
                          'Nivel ${widget.difficulty.label} (${widget.difficulty.gridLabel})',
                          style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.inkSoft,
                              fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.pastelYellow,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.line, width: 1.5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Text('⏱️', style: TextStyle(fontSize: 26)),
                          const SizedBox(width: 10),
                          Text(
                            'Tiempo: ${formatTime(widget.seconds)}',
                            style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                                color: AppColors.ink),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.chipCount} ${widget.chipCount == 1 ? "ficha" : "fichas"}',
                      style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.inkSoft,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: BigButton(
                            label: 'Volver a jugar',
                            icon: Icons.replay,
                            color: AppColors.mint,
                            expanded: true,
                            onPressed: _playAgain,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: BigButton(
                            label: 'Elegir otra lista',
                            icon: Icons.list_alt,
                            color: AppColors.skyBlue,
                            expanded: true,
                            onPressed: _chooseAnotherList,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
