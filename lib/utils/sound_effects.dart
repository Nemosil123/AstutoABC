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

import 'package:audioplayers/audioplayers.dart';

/// Efectos de sonido cortos (sin texto a voz).
///
/// - acierto: ficha colocada correctamente
/// - error: ficha soltada en sitio incorrecto
/// - pantalla: ronda completada
/// - victoria / aplausos: celebración final
class SoundEffects {
  SoundEffects._();
  static final SoundEffects instance = SoundEffects._();

  static const String _acierto = 'sounds/acierto.wav';
  static const String _error = 'sounds/error.wav';
  static const String _ronda = 'sounds/pantalla.wav';
  static const String _victoria = 'sounds/victoria.wav';
  static const String _aplausos = 'sounds/aplausos.wav';

  final AudioPlayer _aciertoPlayer = AudioPlayer();
  final AudioPlayer _errorPlayer = AudioPlayer();
  final AudioPlayer _rondaPlayer = AudioPlayer();
  final AudioPlayer _victoriaPlayer = AudioPlayer();
  final AudioPlayer _aplausosPlayer = AudioPlayer();

  bool enabled = true;

  Future<void> init() async {
    for (final player in <AudioPlayer>[
      _aciertoPlayer,
      _errorPlayer,
      _rondaPlayer,
      _victoriaPlayer,
      _aplausosPlayer,
    ]) {
      await player.setReleaseMode(ReleaseMode.stop);
    }
  }

  Future<void> _play(AudioPlayer player, String asset) async {
    if (!enabled) return;
    try {
      await player.stop();
      await player.play(AssetSource(asset));
    } catch (_) {
      // Un fallo de audio nunca debe romper el juego.
    }
  }

  Future<void> playAcierto() => _play(_aciertoPlayer, _acierto);
  Future<void> playError() => _play(_errorPlayer, _error);
  Future<void> playPantalla() => _play(_rondaPlayer, _ronda);
  Future<void> playVictoria() => _play(_victoriaPlayer, _victoria);
  Future<void> playAplausos() => _play(_aplausosPlayer, _aplausos);

  Future<void> dispose() async {
    await _aciertoPlayer.dispose();
    await _errorPlayer.dispose();
    await _rondaPlayer.dispose();
    await _victoriaPlayer.dispose();
    await _aplausosPlayer.dispose();
  }
}
