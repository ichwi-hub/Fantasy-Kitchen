import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:audioplayers/audioplayers.dart';
import '../theme/app_colors.dart';
import '../models/recipe.dart';

class CookingModeScreen extends StatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  State<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends State<CookingModeScreen> {
  int _currentStepIndex = 0;
  Duration _elapsedTime = Duration.zero;
  bool _isTimerRunning = false;
  late Timer _timer;
  
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechEnabled = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _startTimer();
  }

  Future<void> _initSpeech() async {
    _speechEnabled = await _speech.initialize();
    if (mounted) setState(() {});
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isTimerRunning) {
        setState(() {
          _elapsedTime = Duration(seconds: _elapsedTime.inSeconds + 1);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  void _nextStep() {
    if (_currentStepIndex < widget.recipe.steps.length - 1) {
      setState(() => _currentStepIndex++);
    }
  }

  void _previousStep() {
    if (_currentStepIndex > 0) {
      setState(() => _currentStepIndex--);
    }
  }

  void _toggleTimer() {
    setState(() => _isTimerRunning = !_isTimerRunning);
  }

  void _resetTimer() {
    setState(() {
      _elapsedTime = Duration.zero;
      _isTimerRunning = false;
    });
  }

  void _listenForVoiceCommand() async {
    if (!_speechEnabled) return;

    setState(() => _isListening = true);
    
    await _speech.listen(
      onResult: (result) {
        final command = result.recognizedWords.toLowerCase();
        if (command.contains('далее') || command.contains('следующий')) {
          _nextStep();
        } else if (command.contains('назад') || command.contains('предыдущий')) {
          _previousStep();
        } else if (command.contains('таймер')) {
          _toggleTimer();
        }
        setState(() => _isListening = false);
      },
      localeId: 'ru_RU',
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentStep = widget.recipe.steps[_currentStepIndex];
    final totalSteps = widget.recipe.steps.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ритуал приготовления'),
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Timer display
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, size: 18, color: AppColors.accent),
                const SizedBox(width: 8),
                Text(
                  _formatDuration(_elapsedTime),
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.parchment,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Шаг ${_currentStepIndex + 1} из $totalSteps',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 16,
                        color: AppColors.parchment,
                      ),
                    ),
                  ),
                  Text(
                    '${((_currentStepIndex + 1) / totalSteps * 100).toInt()}%',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 16,
                      color: AppColors.accent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            LinearProgressIndicator(
              value: (_currentStepIndex + 1) / totalSteps,
              backgroundColor: AppColors.cardBackground,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
              minHeight: 8,
            ),

            // Step content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step number badge
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: AppColors.accent, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          '${_currentStepIndex + 1}',
                          style: const TextStyle(
                            fontFamily: 'CormorantGaramond',
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Instruction text
                    Text(
                      currentStep.instruction,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 22,
                        color: AppColors.parchment,
                        height: 1.6,
                      ),
                    ),

                    // Timer hint if step has one
                    if (currentStep.timer != null) ...[
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.accent.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, color: AppColors.accent),
                            const SizedBox(width: 8),
                            Text(
                              'Рекомендуемое время: ${currentStep.timer!.inMinutes} мин',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 14,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Controls
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Voice control button
                  if (_speechEnabled)
                    IconButton(
                      onPressed: _isListening ? null : _listenForVoiceCommand,
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: _isListening ? Colors.red : AppColors.accent,
                        size: 32,
                      ),
                      tooltip: 'Голосовое управление',
                    ),

                  const SizedBox(height: 16),

                  // Navigation buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Previous button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _currentStepIndex > 0 ? _previousStep : null,
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Назад'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Timer toggle
                      IconButton.filled(
                        onPressed: _toggleTimer,
                        icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow),
                        iconSize: 32,
                        tooltip: _isTimerRunning ? 'Пауза' : 'Старт таймера',
                      ),
                      const SizedBox(width: 16),

                      // Next button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _currentStepIndex < totalSteps - 1 ? _nextStep : null,
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Далее'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Reset timer button
                  TextButton.icon(
                    onPressed: _resetTimer,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Сбросить таймер'),
                    onPressed: _elapsedTime.inSeconds > 0 ? _resetTimer : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
