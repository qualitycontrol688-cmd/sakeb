import 'package:porcupine_flutter/porcupine.dart';
import 'package:porcupine_flutter/porcupine_manager.dart';
import 'package:porcupine_flutter/porcupine_error.dart';

class WakeWordService {
  PorcupineManager? _porcupineManager;
  
  // Picovoice Console থেকে আপনার Access Key টি এখানে দিতে হবে
  final String _accessKey = "YOUR_PICOVOICE_ACCESS_KEY"; 

  Future<void> startListening(Function(bool) onDetected) async {
    try {
      // 'Jarvis' wake word এর জন্য built-in keyword ব্যবহার করছি
      // নোট: অনেক সময় 'Jarvis' প্রি-বিল্ট থাকে না, সেক্ষেত্রে কাস্টম মডেল ফাইল ব্যবহার করতে হয়।
      _porcupineManager = await PorcupineManager.fromBuiltInKeywords(
        _accessKey,
        [BuiltInKeyword.JARVIS], 
        (keywordIndex) {
          if (keywordIndex == 0) {
            print("Jarvis detected!");
            onDetected(true);
          }
        }
      );

      await _porcupineManager?.start();
      print("Wake word detection started...");
    } on PorcupineException catch (e) {
      print("Porcupine Error: ${e.message}");
    }
  }

  Future<void> stopListening() async {
    await _porcupineManager?.stop();
    await _porcupineManager?.delete();
    _porcupineManager = null;
  }
}
