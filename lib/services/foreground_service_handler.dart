import 'dart:isolate';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'wake_word_service.dart';

// এই ক্লাসটি ব্যাকগ্রাউন্ডে রান করবে
class MyForegroundHandler extends TaskHandler {
  WakeWordService? _wakeWordService;

  @override
  void onStart(DateTime timestamp, SendPort? sendPort) async {
    _wakeWordService = WakeWordService();
    // Wake word লিসেনার শুরু করা
    await _wakeWordService?.startListening((detected) {
      if (detected) {
        // Wake word শোনা গেলে মেইন UI বা অন্য থ্রেডে মেসেজ পাঠানো
        sendPort?.send('wake_word_detected');
      }
    });
  }

  @override
  void onRepeatEvent(DateTime timestamp, SendPort? sendPort) async {
    // এখানে চাইলে পিরিওডিক কাজ করা যায়
  }

  @override
  void onDestroy(DateTime timestamp, SendPort? sendPort) async {
    await _wakeWordService?.stopListening();
  }

  @override
  void onNotificationPressed() {
    // নোটিফিকেশনে ক্লিক করলে কি হবে
    FlutterForegroundTask.launchApp();
  }
}
