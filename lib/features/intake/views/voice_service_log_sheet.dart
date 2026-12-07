import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/di/locator.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/services/voice/voice_log_parser.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../core/widgets/info_description_box.dart';
import '../../../l10n/app_localizations.dart';

class VoiceServiceLogSheet extends StatefulWidget {
  const VoiceServiceLogSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const VoiceServiceLogSheet(),
    );
  }

  @override
  State<VoiceServiceLogSheet> createState() => _VoiceServiceLogSheetState();
}

class _VoiceServiceLogSheetState extends State<VoiceServiceLogSheet> {
  final SpeechToText _speechToText = SpeechToText();
  final TextEditingController _transcriptController = TextEditingController();

  bool _speechAvailable = false;
  bool _isListening = false;
  bool _isManualListeningActive = false;
  bool _isStartingSession = false;
  bool _isInitializing = true;
  bool _isUpdatingFromSpeech = false;
  int _consecutiveErrors = 0;
  Timer? _restartTimer;
  Timer? _startWatchdogTimer;
  String _committedText = '';
  String _currentChunk = '';
  String? _resolvedLocaleId;
  DateTime? _lastSpeechResultAt;
  String? _statusMessage;

  late int _defaultMileageKm;
  late VoiceParsedServiceLog _parsedLog;

  static const List<String> _samplePhrases = [
    'Changed front brake pads and rotors at 185000 km for 45000 dram with Master Karen',
    'Engine oil and filter change 186500 km 32000 dram at Liqui Moly',
    'Replaced front shock absorbers at 188000 km for 85000 dram with Gago Varpet',
  ];

  @override
  void initState() {
    super.initState();
    final activeVehicle = Locator.timelineController.activeVehicle;
    _defaultMileageKm = activeVehicle?.mileageKm ?? 184250;
    _parsedLog = VoiceLogParser.parse('', defaultOdometerKm: _defaultMileageKm);

    _transcriptController.addListener(_onTranscriptChanged);
    _initSpeech();
  }

  @override
  void dispose() {
    _isManualListeningActive = false;
    _restartTimer?.cancel();
    _restartTimer = null;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;
    if (_speechToText.statusListener == _onSpeechStatus) {
      _speechToText.statusListener = null;
    }
    if (_speechToText.errorListener == _onSpeechError) {
      _speechToText.errorListener = null;
    }
    _speechToText.cancel();
    _transcriptController.removeListener(_onTranscriptChanged);
    _transcriptController.dispose();
    super.dispose();
  }

  void _onTranscriptChanged() {
    if (!_isUpdatingFromSpeech) {
      _committedText = _transcriptController.text.trim();
      _currentChunk = '';
    }
    setState(() {
      _parsedLog = VoiceLogParser.parse(
        _transcriptController.text,
        defaultOdometerKm: _defaultMileageKm,
      );
    });
  }

  void _commitCurrentChunk() {
    if (_currentChunk.trim().isNotEmpty) {
      _committedText = [
        _committedText,
        _currentChunk.trim(),
      ].where((s) => s.isNotEmpty).join(' ');
      _currentChunk = '';
    }
  }

  bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

  void _onSpeechStatus(String status) {
    if (!mounted) return;
    if (status == 'listening') {
      _startWatchdogTimer?.cancel();
      _startWatchdogTimer = null;
      _consecutiveErrors = 0;
      if (!_isListening) {
        setState(() {
          _isListening = true;
        });
      }
      return;
    }

    // Only restart once the native recognizer has fully finished ('done' or
    // iOS 'doneNoResult'). Restarting on 'notListening' or finalResult collides
    // with iOS AVAudioSession teardown / Android recognizer cleanup.
    if (status == 'done' || status == 'doneNoResult') {
      if (_isManualListeningActive) {
        _commitCurrentChunk();
        _scheduleRestart(Duration(milliseconds: _isIOS ? 500 : 350));
      } else {
        setState(() {
          _isListening = false;
        });
      }
    }
  }

  void _onSpeechError(SpeechRecognitionError errorNotification) {
    if (!mounted) return;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;
    final msg = errorNotification.errorMsg.toLowerCase();
    final isRecoverable =
        msg.contains('timeout') ||
        msg.contains('no_match') ||
        msg.contains('busy') ||
        msg.contains('retry') ||
        msg.contains('already_active') ||
        msg.contains('interrupted');

    if (_isManualListeningActive && isRecoverable && _consecutiveErrors < 5) {
      _consecutiveErrors++;
      _commitCurrentChunk();
      final delayMs = (msg.contains('busy') || msg.contains('already_active'))
          ? 700
          : (_isIOS ? 500 : 350);
      _scheduleRestart(Duration(milliseconds: delayMs));
      return;
    }

    _restartTimer?.cancel();
    setState(() {
      _isManualListeningActive = false;
      _isListening = false;
      _statusMessage =
          'Microphone paused (${errorNotification.errorMsg}). Tap mic to resume or type below.';
    });
  }

  Future<String?> _resolvePreferredLocaleId() async {
    try {
      final locales = await _speechToText.locales();
      if (locales.isEmpty) return _isIOS ? 'en-US' : null;

      String normalize(String id) => id.toLowerCase().replaceAll('_', '-');

      String? findExact(List<String> preferredIds) {
        for (final target in preferredIds) {
          for (final loc in locales) {
            if (normalize(loc.localeId) == target) {
              return loc.localeId;
            }
          }
        }
        return null;
      }

      final appLang = Locator.themeController.currentLocale.languageCode
          .toLowerCase();

      // Prefer canonical locales supported by both iOS SFSpeechRecognizer and
      // Android SpeechRecognizer. iOS's speech_to_text plugin prepends
      // Locale.preferredLanguages[0] (e.g. "en-AM") to locales() even when
      // Apple has no speech model for that region, causing listening to start
      // without ever firing onResult.
      if (appLang == 'ru') {
        final match = findExact(['ru-ru']);
        if (match != null) return match;
      } else if (appLang == 'hy' && !_isIOS) {
        final match = findExact(['hy-am', 'hy']);
        if (match != null) return match;
      }

      final enMatch = findExact(['en-us', 'en-gb', 'en-au', 'en-ca']);
      if (enMatch != null) return enMatch;

      return _isIOS ? 'en-US' : null;
    } catch (_) {
      return _isIOS ? 'en-US' : null;
    }
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speechToText.initialize(
        onStatus: _onSpeechStatus,
        onError: _onSpeechError,
      );

      // SpeechToText is a singleton whose initialize() returns early once
      // initialized without updating callbacks. Always bind our listeners.
      var hasPerm = available;
      if (available) {
        _speechToText.statusListener = _onSpeechStatus;
        _speechToText.errorListener = _onSpeechError;
        hasPerm = await _speechToText.hasPermission;
        _resolvedLocaleId = await _resolvePreferredLocaleId();
      }

      if (!mounted) return;
      setState(() {
        _speechAvailable = available && hasPerm;
        _isInitializing = false;
        if (!available || !hasPerm) {
          _statusMessage =
              'Microphone or Speech Recognition permission is not granted. Enable both in Settings → Auto Passport, or type below.';
        }
      });

      if (available && hasPerm) {
        await _startListening();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _speechAvailable = false;
        _isInitializing = false;
        _statusMessage =
            'Could not access microphone. Check microphone permissions or type below.';
      });
    }
  }

  void _scheduleRestart(Duration delay) {
    if (!_isManualListeningActive || !mounted) return;
    _restartTimer?.cancel();
    _restartTimer = Timer(delay, () {
      if (!mounted || !_isManualListeningActive) return;
      _startSpeechSession();
    });
  }

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      await _initSpeech();
      return;
    }

    _restartTimer?.cancel();
    _consecutiveErrors = 0;
    _committedText = _transcriptController.text.trim();
    _currentChunk = '';

    setState(() {
      _statusMessage = null;
      _isManualListeningActive = true;
      _isListening = true;
    });

    await _startSpeechSession();
  }

  Future<void> _startSpeechSession() async {
    if (!_isManualListeningActive || _isStartingSession || !mounted) return;
    if (_speechToText.isListening) return;

    _isStartingSession = true;
    _startWatchdogTimer?.cancel();
    try {
      await _speechToText.listen(
        onResult: _onSpeechResult,
        listenOptions: SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          localeId: _resolvedLocaleId,
          listenFor: Duration(seconds: _isIOS ? 55 : 60),
          pauseFor: _isIOS ? null : const Duration(seconds: 5),
        ),
      );

      // On iOS, native listenForSpeech can return false silently if a previous
      // task is still tearing down (and isListening updates asynchronously on
      // the 'listening' status callback). Check after a short grace window.
      if (mounted && _isManualListeningActive) {
        _startWatchdogTimer = Timer(
          const Duration(milliseconds: 1500),
          () async {
            if (!mounted ||
                !_isManualListeningActive ||
                _speechToText.isListening) {
              return;
            }
            if (_consecutiveErrors < 3) {
              _consecutiveErrors++;
              await _speechToText.cancel();
              _scheduleRestart(const Duration(milliseconds: 600));
            } else {
              setState(() {
                _isManualListeningActive = false;
                _isListening = false;
                _statusMessage = 'Microphone could not start. Make sure Dictation & Microphone access are enabled in Settings, or type below.';
              });
            }
          },
        );
      }
    } catch (e) {
      if (!mounted) return;
      if (_isManualListeningActive && _consecutiveErrors < 3) {
        _consecutiveErrors++;
        _scheduleRestart(const Duration(milliseconds: 600));
      } else {
        setState(() {
          _isManualListeningActive = false;
          _isListening = false;
          _statusMessage =
              'Could not start microphone ($e). Tap mic to retry or type below.';
        });
      }
    } finally {
      _isStartingSession = false;
    }
  }

  Future<void> _stopListening() async {
    _isManualListeningActive = false;
    _restartTimer?.cancel();
    _restartTimer = null;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;
    _commitCurrentChunk();
    await _speechToText.stop();
    if (!mounted) return;
    setState(() {
      _isListening = false;
    });
  }

  bool _isNewSegmentAfterPause(String previous, String next) {
    final prevLower = previous.trim().toLowerCase();
    final nextLower = next.trim().toLowerCase();
    if (prevLower.isEmpty || nextLower.isEmpty) return false;

    if (nextLower.startsWith(prevLower) || prevLower.startsWith(nextLower)) {
      return false;
    }

    final prevWords = prevLower.split(RegExp(r'\s+'));
    final nextWords = nextLower.split(RegExp(r'\s+'));

    final firstPrev = prevWords.first;
    final firstNext = nextWords.first;
    if (firstPrev == firstNext ||
        (firstPrev.length >= 3 &&
            firstNext.startsWith(firstPrev.substring(0, 3))) ||
        (firstNext.length >= 3 &&
            firstPrev.startsWith(firstNext.substring(0, 3)))) {
      return false;
    }

    final elapsed = _lastSpeechResultAt != null
        ? DateTime.now().difference(_lastSpeechResultAt!)
        : Duration.zero;
    return prevWords.length >= 2 ||
        elapsed >= const Duration(milliseconds: 1500);
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    if (!mounted || !_isManualListeningActive) return;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;

    final recognized = result.recognizedWords.trim();

    // When the OS speech engine emits an empty result after a silence pause,
    // commit what was already spoken and NEVER wipe the transcript.
    if (recognized.isEmpty) {
      _commitCurrentChunk();
      return;
    }

    _consecutiveErrors = 0;

    // If the engine reset its recognition buffer after a pause and started a
    // brand new phrase, commit the previous chunk so new words only append.
    if (_currentChunk.isNotEmpty &&
        _isNewSegmentAfterPause(_currentChunk, recognized)) {
      _commitCurrentChunk();
    }

    _currentChunk = recognized;
    _lastSpeechResultAt = DateTime.now();

    final combined = [
      _committedText,
      _currentChunk,
    ].where((s) => s.isNotEmpty).join(' ');

    _isUpdatingFromSpeech = true;
    _transcriptController.text = combined;
    _transcriptController.selection = TextSelection.fromPosition(
      TextPosition(offset: _transcriptController.text.length),
    );
    _isUpdatingFromSpeech = false;

    if (result.finalResult) {
      _commitCurrentChunk();
    }
  }

  void _openInManualForm() {
    _stopListening();
    final manualController = Locator.manualEntryController;
    manualController.setPendingVoiceLog(_parsedLog);
    Navigator.of(context).pop();
    context.router.push(ManualEntryFormRoute());
  }

  String _formatNumber(int value) {
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusExtraLarge),
          topRight: Radius.circular(AppDimensions.radiusExtraLarge),
        ),
        border: Border(
          top: BorderSide(color: AppColors.darkBorder, width: 1.5),
          left: BorderSide(color: AppColors.darkBorder, width: 1.5),
          right: BorderSide(color: AppColors.darkBorder, width: 1.5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(child: _buildVoiceCaptureView(context)),
      ),
    );
  }

  Widget _buildVoiceCaptureView(BuildContext context) {
    final hasTranscript = _parsedLog.hasMeaningfulInput;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: AppColors.darkBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.intakeVoiceLogTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    l10n.voiceSheetSubtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Microphone Trigger Banner
        Center(
          child: GestureDetector(
            onTap: _isListening ? _stopListening : _startListening,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
              decoration: BoxDecoration(
                color: _isListening
                    ? const Color(0xFF3B0764)
                    : AppColors.darkSurfaceVariant,
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                  color: _isListening
                      ? const Color(0xFFA855F7)
                      : AppColors.primaryLight,
                  width: 1.5,
                ),
                boxShadow: _isListening
                    ? [
                        BoxShadow(
                          color: const Color(0xFFA855F7)
                              .withValues(alpha: 0.35),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isListening
                        ? Icons.stop_circle_rounded
                        : Icons.mic_rounded,
                    color: _isListening
                        ? const Color(0xFFD8B4FE)
                        : AppColors.primaryLight,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _isInitializing
                        ? l10n.initializingMicrophone
                        : (_isListening
                              ? l10n.listeningTapToStop
                              : l10n.tapToSpeakServiceDetails),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),

        if (_statusMessage != null) ...[
          InfoDescriptionBox.warning(text: _statusMessage!),
          const SizedBox(height: 12),
        ],

        // Editable Live Transcript Box
        TextField(
          controller: _transcriptController,
          maxLines: 2,
          minLines: 2,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.darkBackground,
            hintText: l10n.voiceTranscriptHint,
            hintStyle: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 13,
            ),
            contentPadding: const EdgeInsets.all(12),
            suffixIcon: hasTranscript
                ? IconButton(
                    icon: const Icon(
                      Icons.clear_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => _transcriptController.clear(),
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.darkBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.darkBorder),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Quick Sample Chips for easy testing / 1-tap demo
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _samplePhrases.map((phrase) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  backgroundColor: AppColors.darkSurfaceVariant,
                  side: const BorderSide(color: AppColors.darkBorder),
                  label: Text(
                    phrase,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  onPressed: () {
                    _transcriptController.text = phrase;
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Live Parsed Preview Card
        Text(
          l10n.autoParsedPreviewHeader,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.7,
            color: AppColors.primaryLight,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.darkSurfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasTranscript
                  ? AppColors.primaryLight.withValues(alpha: 0.6)
                  : AppColors.darkBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _parsedLog.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B0764),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: const Color(0xFFA855F7),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      _parsedLog.category.enName,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD8B4FE),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildPreviewMetric(
                      label: l10n.costLabel,
                      value:
                          '${_parsedLog.currency.symbol} ${_formatNumber(_parsedLog.totalCost.toInt())}',
                    ),
                  ),
                  Expanded(
                    child: _buildPreviewMetric(
                      label: l10n.odometerLabel,
                      value: '${_formatNumber(_parsedLog.odometerKm)} km',
                    ),
                  ),
                  Expanded(
                    child: _buildPreviewMetric(
                      label: l10n.workshopLabel,
                      value: _parsedLog.mechanicName,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Bottom Action: Review & validate in Manual Entry Form
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: Text(
              l10n.continueToForm,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            onPressed: hasTranscript ? _openInManualForm : null,
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewMetric({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
