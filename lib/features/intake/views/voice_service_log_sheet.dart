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
  Timer? _startWatchdogTimer;
  String _committedText = '';
  String _currentChunk = '';
  String _selectedSpeechLang = 'en';
  List<LocaleName> _availableLocales = const [];
  String? _resolvedLocaleId;
  DateTime? _lastSpeechResultAt;
  String? _statusMessage;

  late int _defaultMileageKm;
  late VoiceParsedServiceLog _parsedLog;

  static const Map<String, List<String>> _samplePhrasesByLang = {
    'en': [
      'Changed front brake pads and rotors at 185000 km for 45000 dram with Master Karen',
      'Engine oil and filter change 186500 km 32000 dram at Liqui Moly',
      'Replaced front shock absorbers at 188000 km for 85000 dram with Gago Varpet',
    ],
    'hy': [
      'Փոխեցի առջևի կալոդկաները 185000 կմ 45000 դրամ վարպետ Կարենի մոտ',
      'Շարժիչի յուղ և ֆիլտր 186500 կմ 32000 դրամ սերվիսում Liqui Moly',
      'Փոխեցի ամորտիզատորները 188000 կմ 85000 դրամ վարպետ Գագո',
    ],
    'ru': [
      'Поменял передние тормозные колодки 185000 км за 45000 драм у мастера Карена',
      'Заменил масло и фильтр 186500 км 32000 драм в сервисе Liqui Moly',
      'Поменял передние амортизаторы 188000 км 85000 драм у мастера Гаго',
    ],
  };

  List<String> get _currentSamplePhrases =>
      _samplePhrasesByLang[_selectedSpeechLang] ?? _samplePhrasesByLang['en']!;

  @override
  void initState() {
    super.initState();
    final activeVehicle = Locator.timelineController.activeVehicle;
    _defaultMileageKm = activeVehicle?.mileageKm ?? 184250;
    final appLang = Locator.themeController.currentLocale.languageCode
        .toLowerCase();
    _selectedSpeechLang =
        (appLang == 'hy' || appLang == 'ru') ? appLang : 'en';
    _parsedLog = VoiceLogParser.parse(
      '',
      defaultOdometerKm: _defaultMileageKm,
      defaultCurrency: Locator.settingsRepository.displayCurrency,
    );

    _transcriptController.addListener(_onTranscriptChanged);
    _initSpeech();
  }

  @override
  void dispose() {
    _isManualListeningActive = false;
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
        defaultCurrency: Locator.settingsRepository.displayCurrency,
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
      if (!_isListening) {
        setState(() {
          _isListening = true;
        });
      }
      return;
    }

    if (status == 'notListening') {
      _commitCurrentChunk();
      return;
    }

    // When the OS finishes listening after a silence pause, commit what was
    // spoken and stop cleanly (no auto-restart loop). Tapping the mic again
    // appends to the existing transcript without overwriting it.
    if (status == 'done' || status == 'doneNoResult') {
      _commitCurrentChunk();
      setState(() {
        _isManualListeningActive = false;
        _isListening = false;
      });
    }
  }

  void _onSpeechError(SpeechRecognitionError errorNotification) {
    if (!mounted) return;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;
    _commitCurrentChunk();

    final msg = errorNotification.errorMsg.toLowerCase();
    final isNormalSilence =
        msg.contains('timeout') || msg.contains('no_match');

    setState(() {
      _isManualListeningActive = false;
      _isListening = false;
      if (!isNormalSilence) {
        _statusMessage =
            'Microphone paused (${errorNotification.errorMsg}). Tap mic to resume or type below.';
      }
    });
  }

  String? _resolveLocaleForLanguage(String langCode) {
    String normalize(String id) => id.toLowerCase().replaceAll('_', '-');

    String? findExact(List<String> preferredIds) {
      for (final target in preferredIds) {
        for (final loc in _availableLocales) {
          if (normalize(loc.localeId) == target) {
            return loc.localeId;
          }
        }
      }
      return null;
    }

    if (langCode == 'ru') {
      return findExact(['ru-ru', 'ru']) ?? (_isIOS ? 'ru-RU' : 'ru_RU');
    }
    if (langCode == 'hy') {
      final exact = findExact(['hy-am', 'hy']);
      if (exact != null) return exact;
      // Android Google Speech supports Armenian online even if not listed in
      // offline locales(); iOS SFSpeechRecognizer only works if Apple lists it.
      return _isIOS ? null : 'hy_AM';
    }
    return findExact(['en-us', 'en-gb', 'en-au', 'en-ca']) ??
        (_isIOS ? 'en-US' : 'en_US');
  }

  Future<void> _switchSpeechLanguage(String langCode) async {
    if (_selectedSpeechLang == langCode) return;

    final wasListening = _isManualListeningActive;
    _isManualListeningActive = false;
    _startWatchdogTimer?.cancel();
    _startWatchdogTimer = null;
    _committedText = '';
    _currentChunk = '';
    _transcriptController.clear();
    if (_speechToText.isListening) {
      await _speechToText.stop();
    }

    final resolved = _resolveLocaleForLanguage(langCode);
    if (!mounted) return;

    if (resolved == null) {
      setState(() {
        _selectedSpeechLang = langCode;
        _resolvedLocaleId = null;
        _isListening = false;
        _statusMessage =
            'Armenian voice dictation is not supported by Apple Speech Recognition on this iOS device. Switch to EN or РУС to dictate, or type in Armenian below.';
      });
      return;
    }

    setState(() {
      _selectedSpeechLang = langCode;
      _resolvedLocaleId = resolved;
      _statusMessage = null;
      _isListening = false;
    });

    if (wasListening && _speechAvailable) {
      await Future<void>.delayed(Duration(milliseconds: _isIOS ? 450 : 250));
      if (!mounted) return;
      await _startListening();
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
        try {
          _availableLocales = await _speechToText.locales();
        } catch (_) {
          _availableLocales = const [];
        }
        _resolvedLocaleId = _resolveLocaleForLanguage(_selectedSpeechLang);
        // If iOS does not support Armenian speech recognition when app UI is
        // in Armenian, fall back cleanly to English speech while keeping UI HY.
        if (_resolvedLocaleId == null && _selectedSpeechLang == 'hy') {
          _selectedSpeechLang = 'en';
          _resolvedLocaleId = _resolveLocaleForLanguage('en');
        }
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

  Future<void> _startListening() async {
    if (!_speechAvailable) {
      await _initSpeech();
      return;
    }

    if (_resolvedLocaleId == null) {
      setState(() {
        _isManualListeningActive = false;
        _isListening = false;
        _statusMessage =
            'Armenian voice dictation is not supported by Apple Speech Recognition on this iOS device. Switch to EN or РУС to dictate, or type in Armenian below.';
      });
      return;
    }

    // Preserve everything already in the text field so new speech only appends.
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
          pauseFor: _isIOS ? null : const Duration(seconds: 6),
        ),
      );

      if (mounted && _isManualListeningActive) {
        _startWatchdogTimer = Timer(
          const Duration(milliseconds: 1500),
          () async {
            if (!mounted ||
                !_isManualListeningActive ||
                _speechToText.isListening) {
              return;
            }
            await _speechToText.cancel();
            if (!mounted) return;
            setState(() {
              _isManualListeningActive = false;
              _isListening = false;
            });
          },
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isManualListeningActive = false;
        _isListening = false;
        _statusMessage =
            'Could not start microphone ($e). Tap mic to retry or type below.';
      });
    } finally {
      _isStartingSession = false;
    }
  }

  Future<void> _stopListening() async {
    _isManualListeningActive = false;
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
        const SizedBox(height: 12),

        // Speech Recognition Language Selector (EN / ՀԱՅ / РУС)
        Row(
          children: [
            _buildSpeechLangChip(code: 'en', label: 'EN'),
            const SizedBox(width: 8),
            _buildSpeechLangChip(code: 'hy', label: 'ՀԱՅ'),
            const SizedBox(width: 8),
            _buildSpeechLangChip(code: 'ru', label: 'РУС'),
          ],
        ),
        const SizedBox(height: 14),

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
            children: _currentSamplePhrases.map((phrase) {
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

  Widget _buildSpeechLangChip({
    required String code,
    required String label,
  }) {
    final isSelected = _selectedSpeechLang == code;
    return Expanded(
      child: GestureDetector(
        onTap: () => _switchSpeechLanguage(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.darkBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryLight : AppColors.darkBorder,
              width: isSelected ? 1.3 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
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
