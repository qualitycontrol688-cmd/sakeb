import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'services/foreground_service_handler.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JarvisApp());
}

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jarvis Hands-free',
      theme: ThemeData.dark(useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  ReceivePort? _receivePort;
  stt.SpeechToText _speech = stt.SpeechToText();
  FlutterTts _tts = FlutterTts();
  AudioPlayer _audioPlayer = AudioPlayer();
  
  bool _isListening = false;
  String _lastWords = "";
  String _response = "I am waiting for your command, Sir.";

  // Gemini Setup
  final model = GenerativeModel(
    model: 'gemini-1.5-flash',
    apiKey: 'YOUR_GEMINI_API_KEY',
  );

  @override
  void initState() {
    super.initState();
    _initForegroundTask();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.microphone,
      Permission.notification,
      Permission.ignoreBatteryOptimizations,
    ].request();
  }

  void _initForegroundTask() {
    FlutterForegroundTask.init(
      notificationOptions: const NotificationOptions(
        id: 888,
        channelId: 'jarvis_service',
        channelName: 'Jarvis Wake Word Service',
        channelDescription: 'Listening for Jarvis wake word...',
        channelImportance: NotificationImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      foregroundTaskOptions: const ForegroundTaskOptions(
        interval: 5000,
        isOnceEvent: false,
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  Future<bool> _startService() async {
    if (await FlutterForegroundTask.isRunningService) {
      _receivePort = FlutterForegroundTask.receivePort;
    } else {
      _receivePort = await FlutterForegroundTask.startService(
        notificationTitle: 'Jarvis Active',
        notificationText: 'Listening for "Jarvis"...',
        callback: startCallback,
      );
    }

    _receivePort?.listen((message) {
      if (message == 'wake_word_detected') {
        _handleWakeWord();
      }
    });

    return true;
  }

  // Wake Word শোনার পর যা হবে
  void _handleWakeWord() async {
    print("Wake word received in UI!");
    
    // ১. বিফ সাউন্ড প্লে করা
    await _audioPlayer.play(AssetSource('sounds/beep.wav'));

    // ২. STT শুরু করা
    _startListeningToCommand();
  }

  void _startListeningToCommand() async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _lastWords = result.recognizedWords;
            if (result.finalResult) {
              _processCommand(_lastWords);
            }
          });
        },
      );
    }
  }

  void _processCommand(String command) async {
    setState(() => _isListening = false);
    if (command.isEmpty) return;

    try {
      // ৩. Gemini থেকে উত্তর আনা
      final content = [Content.text(command)];
      final response = await model.generateContent(content);
      
      setState(() {
        _response = response.text ?? "I couldn't understand that, Sir.";
      });

      // ৪. TTS দিয়ে কথা বলা
      await _tts.speak(_response);
    } catch (e) {
      print("Gemini Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Jarvis AI")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_isListening ? "Listening..." : "Waiting for 'Jarvis'"),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("Command: $_lastWords", style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text("Jarvis: $_response"),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _startService,
              child: const Text("Start Jarvis Service"),
            )
          ],
        ),
      ),
    );
  }
}

// Global callback for foreground task
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(MyForegroundHandler());
}
