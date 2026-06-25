import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../models/quiz_model.dart';
import '../services/tts_service.dart';

enum NarrationState { idle, preparing, playing, stopped, error }
enum QuizState { hidden, active, wrongAnswer, success }

class StoryProvider extends ChangeNotifier implements TtsSpeechHandler {
  final TtsService _ttsService = TtsService();

  
  final String storyText = "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...";
  
  QuizModel quiz = QuizModel(
    question: "What colour was Pip the Robot's lost gear?",
    options: ["Red", "Green", "Blue", "Yellow"],
    answer: "Blue",
  );
  
  
  NarrationState _narrationState = NarrationState.idle;
  NarrationState get narrationState => _narrationState;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  
  int? _highlightStart;
  int? get highlightStart => _highlightStart;

  int? _highlightEnd;
  int? get highlightEnd => _highlightEnd;

  
  QuizState _quizState = QuizState.hidden;
  QuizState get quizState => _quizState;

  String? _selectedOption;
  String? get selectedOption => _selectedOption;

  final Set<String> _wrongOptions = {};
  Set<String> get wrongOptions => _wrongOptions;

  
  bool _useElevenLabs = false;
  bool get useElevenLabs => _useElevenLabs;

  String _elevenLabsApiKey = '';
  String get elevenLabsApiKey => _elevenLabsApiKey;

  String _elevenLabsVoiceId = '21m0aTcmKKGxJuK9Wyb0'; 
  String get elevenLabsVoiceId => _elevenLabsVoiceId;

  
  Timer? _highlightSimulationTimer;
  List<String> _words = [];
  List<int> _wordStartIndices = [];
  List<int> _wordEndIndices = [];
  int _simulatedWordIndex = 0;

  StoryProvider() {
    _ttsService.setHandler(this);
    _initProvider();
  }

  Future<void> _initProvider() async {
    await _loadQuizJson();
    await _loadSettings();
    _precomputeWordIndices();
  }

  Future<void> _loadQuizJson() async {
    try {
      final String quizJsonRaw = await rootBundle.loadString('assets/quiz.json');
      final Map<String, dynamic> parsed = jsonDecode(quizJsonRaw);
      quiz = QuizModel.fromJson(parsed);
    } catch (e) {
      quiz = QuizModel(
        question: "What colour was Pip the Robot's lost gear?",
        options: ["Red", "Green", "Blue", "Yellow"],
        answer: "Blue",
      );
    }
    notifyListeners();
  }

  void _precomputeWordIndices() {
    _words = storyText.split(RegExp(r'\s+'));
    _wordStartIndices = [];
    _wordEndIndices = [];
    int currentIndex = 0;
    for (var word in _words) {
      
      final int start = storyText.indexOf(word, currentIndex);
      if (start != -1) {
        _wordStartIndices.add(start);
        _wordEndIndices.add(start + word.length);
        currentIndex = start + word.length;
      }
    }
  }

  

  @override
  void onSpeechStart() {
    _narrationState = NarrationState.playing;
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void onSpeechProgress(int startOffset, int endOffset, String word) {
    _highlightStart = startOffset;
    _highlightEnd = endOffset;
    notifyListeners();
  }

  @override
  void onSpeechComplete() {
    _narrationState = NarrationState.idle;
    _highlightStart = null;
    _highlightEnd = null;
    _stopHighlightSimulation();

    
    if (_quizState == QuizState.hidden) {
      _quizState = QuizState.active;
    }
    notifyListeners();
  }

  @override
  void onSpeechError(String message) {
    
    _errorMessage = message;
    _narrationState = NarrationState.error;
    _highlightStart = null;
    _highlightEnd = null;
    _stopHighlightSimulation();
    notifyListeners();

    
    Timer(const Duration(seconds: 4), () {
      if (_narrationState == NarrationState.error) {
        _narrationState = NarrationState.idle;
        notifyListeners();
      }
    });
  }

  

  Future<void> startNarration() async {
    _narrationState = NarrationState.preparing;
    _highlightStart = null;
    _highlightEnd = null;
    notifyListeners();

    if (_useElevenLabs) {
      
      _startHighlightSimulation();
    }

    await _ttsService.speak(
      text: storyText,
      useElevenLabs: _useElevenLabs,
      apiKey: _elevenLabsApiKey,
      voiceId: _elevenLabsVoiceId,
    );
  }

  Future<void> stopNarration() async {
    await _ttsService.stop();
    _narrationState = NarrationState.stopped;
    _highlightStart = null;
    _highlightEnd = null;
    _stopHighlightSimulation();
    notifyListeners();
  }

  

  void _startHighlightSimulation() {
    _stopHighlightSimulation();
    _simulatedWordIndex = 0;

    
    
    const durationPerWord = Duration(milliseconds: 410);

    _highlightSimulationTimer = Timer.periodic(durationPerWord, (timer) {
      if (_simulatedWordIndex < _words.length) {
        _highlightStart = _wordStartIndices[_simulatedWordIndex];
        _highlightEnd = _wordEndIndices[_simulatedWordIndex];
        _simulatedWordIndex++;
        notifyListeners();
      } else {
        _stopHighlightSimulation();
      }
    });
  }

  void _stopHighlightSimulation() {
    _highlightSimulationTimer?.cancel();
    _highlightSimulationTimer = null;
  }

  

  void checkAnswer(String selectedOption) {
    _selectedOption = selectedOption;

    if (selectedOption == quiz.answer) {
      _quizState = QuizState.success;
      notifyListeners();
    } else {
      
      _wrongOptions.add(selectedOption);
      _quizState = QuizState.wrongAnswer;
      notifyListeners();

      
      Timer(const Duration(milliseconds: 600), () {
        if (_quizState == QuizState.wrongAnswer) {
          _quizState = QuizState.active;
          notifyListeners();
        }
      });
    }
  }

  void resetQuiz() {
    _quizState = QuizState.hidden;
    _selectedOption = null;
    _wrongOptions.clear();
    _highlightStart = null;
    _highlightEnd = null;
    stopNarration();
    notifyListeners();
  }

  

  Future<void> updateSettings({
    required bool useElevenLabs,
    required String apiKey,
    required String voiceId,
  }) async {
    _useElevenLabs = useElevenLabs;
    _elevenLabsApiKey = apiKey;
    _elevenLabsVoiceId = voiceId;
    notifyListeners();
    await _saveSettings();
  }

  Future<void> clearAudioCache() async {
    await _ttsService.clearCache();
  }

  Future<File> _getSettingsFile() async {
    final Directory docDir = await getApplicationDocumentsDirectory();
    return File("${docDir.path}/settings.json");
  }

  Future<void> _saveSettings() async {
    try {
      final File file = await _getSettingsFile();
      final Map<String, dynamic> data = {
        'useElevenLabs': _useElevenLabs,
        'elevenLabsApiKey': _elevenLabsApiKey,
        'elevenLabsVoiceId': _elevenLabsVoiceId,
      };
      await file.writeAsString(jsonEncode(data));
    } catch (_) {}
  }

  Future<void> _loadSettings() async {
    try {
      final File file = await _getSettingsFile();
      if (await file.exists()) {
        final Map<String, dynamic> data = jsonDecode(await file.readAsString());
        _useElevenLabs = data['useElevenLabs'] as bool? ?? false;
        _elevenLabsApiKey = data['elevenLabsApiKey'] as String? ?? '';
        _elevenLabsVoiceId = data['elevenLabsVoiceId'] as String? ?? '21m0aTcmKKGxJuK9Wyb0';
        notifyListeners();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _stopHighlightSimulation();
    _ttsService.dispose();
    super.dispose();
  }
}
