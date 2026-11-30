import 'package:flutter/material.dart';
import '../audio/audio_service.dart';
import '../theme/app_theme.dart';

class PronunciationCheckButton extends StatefulWidget {
  final String targetText;
  final String langCode;

  const PronunciationCheckButton({
    super.key,
    required this.targetText,
    required this.langCode,
  });

  @override
  State<PronunciationCheckButton> createState() =>
      _PronunciationCheckButtonState();
}

class _PronunciationCheckButtonState extends State<PronunciationCheckButton> {
  bool _listening = false;
  String? _heard;
  bool? _matched;

  Future<void> _toggle() async {
    if (_listening) {
      await AudioService.stopListening();
      if (mounted) setState(() => _listening = false);
      return;
    }

    setState(() {
      _listening = true;
      _heard = null;
      _matched = null;
    });

    final started = await AudioService.startListening(
      langCode: widget.langCode,
      onResult: (words, isFinal) {
        if (!mounted) return;
        final ok = AudioService.matchesPronunciation(words, widget.targetText);
        setState(() {
          _heard = words;
          if (isFinal) {
            _listening = false;
            _matched = ok;
          }
        });
        if (isFinal) {
          if (ok) {
            AudioService.playCorrect();
          } else {
            AudioService.playWrong();
          }
        }
      },
      onUnavailable: () {
        if (!mounted) return;
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone speech recognition unavailable on this device.'),
          ),
        );
      },
    );

    if (!started && mounted) {
      setState(() => _listening = false);
    }
  }

  @override
  void dispose() {
    if (_listening) {
      AudioService.stopListening();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: _listening ? AppColors.coral : AppColors.primary,
            side: BorderSide(
              color: _listening ? AppColors.coral : AppColors.primary,
              width: 1.8,
            ),
          ),
          onPressed: _toggle,
          icon: Icon(_listening ? Icons.mic_rounded : Icons.mic_none_rounded),
          label: Text(_listening ? 'Listening...' : 'Speak & Check'),
        ),
        if (_heard != null && _heard!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            _matched == true
                ? 'Great pronunciation! Heard: "$_heard"'
                : (_matched == false
                    ? 'Heard: "$_heard" — tap Listen and try again'
                    : 'Heard: "$_heard"'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _matched == true
                  ? AppColors.mintDark
                  : (_matched == false ? AppColors.coral : AppColors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}
