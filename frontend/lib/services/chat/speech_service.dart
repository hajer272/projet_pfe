import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;

  Future<bool> initialize() async {//bech kif nsajel ysm3ni w ykhdem
    if (_isInitialized) return true;

    final status = await Permission.microphone.request();
    if (!status.isGranted) return false;

    _isInitialized = await _speech.initialize(
      onError: (error) {
        if (error.errorMsg != 'error_speech_timeout' &&
            error.errorMsg != 'error_no_match') {
          print('[SpeechService] Error: ${error.errorMsg}');
        }
      },
      onStatus: (status) => print('[SpeechService] Status: $status'),
      debugLogging: false,
    );

    return _isInitialized;
  }

  bool get isListening => _speech.isListening;
  bool get isAvailable => _isInitialized;

  Future<void> startListening({//ye5dh lquestion w yb3thha lel backend
    required void Function(String text) onResult,
    required void Function() onDone,
    String localeId = 'fr_FR',//langue par défaut
  }) async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) return;
    }

    final locales = await _speech.locales();
    String selectedLocale = localeId;

    final frLocale = locales.where(
      (l) => l.localeId.startsWith('fr'),
    ).toList();

    if (frLocale.isNotEmpty) {
      selectedLocale = frLocale.first.localeId;
    } else if (locales.isNotEmpty) {
      selectedLocale = locales.first.localeId;
    }

    print('[SpeechService] Using locale: $selectedLocale');

    await _speech.listen(
      onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          onResult(result.recognizedWords);
          if (result.finalResult) {
            onDone();
          }
        }
      },
      localeId: selectedLocale,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 4),
      partialResults: true,
      cancelOnError: false,
      listenMode: ListenMode.confirmation,
    );
  }

  Future<void> stopListening() async {
    if (_speech.isListening) {
      await _speech.stop();
    }
  }

  Future<void> cancel() async {
    await _speech.cancel();
  }

  void dispose() {
    _speech.cancel();
  }
}