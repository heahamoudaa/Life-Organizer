import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();

  Future<bool> initialize() => _speech.initialize();

  Future<void> listen({
    required String localeId,
    required void Function(String) onWords,
    required void Function(bool) onStatus,
  }) async {
    await _speech.listen(
      localeId: localeId,
      listenFor: const Duration(minutes: 1),
      pauseFor: const Duration(seconds: 10),
      listenMode: ListenMode.dictation,
      partialResults: true,
      cancelOnError: false,
      onResult: (result) => onWords(result.recognizedWords),
    );
    onStatus(true);
  }

  Future<void> stop(void Function(bool) onStatus) async {
    await _speech.stop();
    onStatus(false);
  }
}
