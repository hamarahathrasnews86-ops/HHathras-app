import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Minimal controls for reading a news article aloud in the device's Hindi voice.
class NewsSpeechButton extends StatefulWidget {
  const NewsSpeechButton({
    super.key,
    required this.title,
    required this.content,
  });

  final String title;
  final String content;

  @override
  State<NewsSpeechButton> createState() => _NewsSpeechButtonState();
}

class _NewsSpeechButtonState extends State<NewsSpeechButton> {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;
  bool _isPaused = false;
  bool _stopRequested = false;
  double _speedMultiplier = 1;
  String? _activeChunk;
  Completer<void>? _activeChunkCompletion;

  double get _speechRate => 0.45 * _speedMultiplier;

  @override
  void initState() {
    super.initState();
    _tts.setStartHandler(() {
      if (mounted && !_isSpeaking) setState(() => _isSpeaking = true);
    });
    _tts.setCompletionHandler(() {
      if (!_isPaused && !(_activeChunkCompletion?.isCompleted ?? true)) {
        _activeChunkCompletion!.complete();
      }
      if (mounted && !_isPaused && _activeChunk == null) {
        setState(() => _isSpeaking = false);
      }
    });
    _tts.setCancelHandler(() {
      if (mounted && !_isPaused) setState(() => _isSpeaking = false);
    });
    _tts.setErrorHandler((_) {
      _stopRequested = true;
      final chunkCompletion = _activeChunkCompletion;
      if (chunkCompletion != null && !chunkCompletion.isCompleted) {
        chunkCompletion.complete();
      }
      if (mounted) setState(() => _isSpeaking = false);
    });
  }

  List<String> _textChunks(String text) {
    final chunks = <String>[];
    var start = 0;
    while (start < text.length) {
      var end = start + 3000;
      if (end >= text.length) {
        end = text.length;
      } else {
        final breakAt = text.lastIndexOf(' ', end);
        if (breakAt > start) end = breakAt;
      }
      final chunk = text.substring(start, end).trim();
      if (chunk.isNotEmpty) chunks.add(chunk);
      start = end;
    }
    return chunks;
  }

  Future<void> _toggleSpeech() async {
    if (_isSpeaking) {
      if (_isPaused) {
        await _resumeSpeech();
      } else {
        await _pauseSpeech();
      }
      return;
    }

    final text = '${widget.title}. ${widget.content}'.trim();
    if (text.isEmpty) return;

    _stopRequested = false;
    setState(() {
      _isSpeaking = true;
      _isPaused = false;
    });

    try {
      final hindiAvailable = await _tts.isLanguageAvailable('hi-IN');
      await _tts.setLanguage(
        hindiAvailable == true || hindiAvailable == 1 ? 'hi-IN' : 'en-US',
      );
      await _tts.setSpeechRate(_speechRate);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      // Drive the chunks from the completion callback. This keeps pause/resume
      // working consistently on Android, iOS, and web.
      await _tts.awaitSpeakCompletion(false);

      for (final chunk in _textChunks(text)) {
        if (_stopRequested) break;
        _activeChunk = chunk;
        final chunkCompletion = Completer<void>();
        _activeChunkCompletion = chunkCompletion;
        await _tts.speak(chunk);
        await chunkCompletion.future;
      }
    } catch (_) {
      if (mounted && !_stopRequested) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read this news aloud.')),
        );
      }
    } finally {
      _activeChunk = null;
      _activeChunkCompletion = null;
      if (mounted) {
        setState(() {
          _isSpeaking = false;
          _isPaused = false;
        });
      }
    }
  }

  Future<void> _pauseSpeech() async {
    if (!_isSpeaking || _isPaused) return;
    setState(() => _isPaused = true);
    try {
      await _tts.pause();
    } catch (_) {
      if (mounted) setState(() => _isPaused = false);
    }
  }

  Future<void> _resumeSpeech() async {
    final chunk = _activeChunk;
    if (chunk == null) {
      if (mounted) setState(() => _isPaused = false);
      return;
    }

    setState(() => _isPaused = false);
    try {
      await _tts.setSpeechRate(_speechRate);
      await _tts.speak(chunk);
    } catch (_) {
      _stopRequested = true;
      final chunkCompletion = _activeChunkCompletion;
      if (chunkCompletion != null && !chunkCompletion.isCompleted) {
        chunkCompletion.complete();
      }
      if (mounted) {
        setState(() {
          _isPaused = true;
          _isSpeaking = false;
        });
      }
    }
  }

  Future<void> _toggleSpeed() async {
    setState(() {
      _speedMultiplier = _speedMultiplier == 1 ? 1.5 : 1;
    });
    await _tts.setSpeechRate(_speechRate);
  }

  @override
  void dispose() {
    _stopRequested = true;
    unawaited(_tts.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: !_isSpeaking
                ? 'Read this news aloud'
                : _isPaused
                    ? 'Resume reading'
                    : 'Pause reading',
            onPressed: _toggleSpeech,
            icon: Icon(
              !_isSpeaking
                  ? Icons.volume_up_outlined
                  : _isPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(42, 36),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: _toggleSpeed,
            child: Text(_speedMultiplier == 1 ? '1×' : '1.5×'),
          ),
        ],
      );
}
