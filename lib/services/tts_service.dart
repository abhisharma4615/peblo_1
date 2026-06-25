import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

abstract class TtsSpeechHandler {
  void onSpeechStart();
  void onSpeechProgress(int startOffset, int endOffset, String word);
  void onSpeechComplete();
  void onSpeechError(String errorMessage);
}

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();

  
  TtsSpeechHandler? _handler;

  
  bool _isPlaying = false;
  String? _currentlyPlayingSource; 

  TtsService() {
    _initNativeTts();
    _initAudioPlayer();
  }

  void setHandler(TtsSpeechHandler handler) {
    _handler = handler;
  }

  void _initNativeTts() {
    _flutterTts.setStartHandler(() {
      _isPlaying = true;
      _currentlyPlayingSource = "native";
      _handler?.onSpeechStart();
    });

    _flutterTts.setCompletionHandler(() {
      _isPlaying = false;
      _currentlyPlayingSource = null;
      _handler?.onSpeechComplete();
    });

    _flutterTts.setErrorHandler((msg) {
      _isPlaying = false;
      _currentlyPlayingSource = null;
      _handler?.onSpeechError("Native TTS Error: $msg");
    });

    _flutterTts.setProgressHandler((String text, int startOffset, int endOffset, String word) {
      if (_isPlaying && _currentlyPlayingSource == "native") {
        _handler?.onSpeechProgress(startOffset, endOffset, word);
      }
    });

    
  }

  void _initAudioPlayer() {
    _audioPlayer.onPlayerStateChanged.listen((PlayerState state) {
      if (state == PlayerState.playing) {
        _isPlaying = true;
        _currentlyPlayingSource = "elevenlabs";
        _handler?.onSpeechStart();
      } else if (state == PlayerState.completed) {
        if (_isPlaying && _currentlyPlayingSource == "elevenlabs") {
          _isPlaying = false;
          _currentlyPlayingSource = null;
          _handler?.onSpeechComplete();
        }
      }
    });

    _audioPlayer.onLog.listen((log) {
      
    });
  }

  
  
  Future<void> speak({
    required String text,
    required bool useElevenLabs,
    required String apiKey,
    required String voiceId,
  }) async {
    
    await stop();

    if (useElevenLabs) {
      if (apiKey.trim().isEmpty) {
        _handler?.onSpeechError("ElevenLabs API Key is missing. Falling back to native voice.");
        await _speakNative(text);
        return;
      }

      _handler?.onSpeechStart(); 
      try {
        final File? cachedFile = await _getCachedOrFetchAudio(text, apiKey, voiceId);
        if (cachedFile != null && await cachedFile.exists()) {
          
          await _audioPlayer.play(DeviceFileSource(cachedFile.path));
        } else {
          throw Exception("Could not retrieve audio from ElevenLabs");
        }
      } catch (e) {
        _handler?.onSpeechError("ElevenLabs audio failed: ${e.toString().replaceAll(apiKey, "xxx")}. Falling back to native voice.");
        await _speakNative(text);
      }
    } else {
      await _speakNative(text);
    }
  }

  Future<void> _speakNative(String text) async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setSpeechRate(0.45); 
      await _flutterTts.setPitch(1.1); 
      await _flutterTts.speak(text);
    } catch (e) {
      _handler?.onSpeechError("Native TTS failed to start: $e");
    }
  }

  
  Future<void> stop() async {
    if (_isPlaying) {
      if (_currentlyPlayingSource == "native") {
        await _flutterTts.stop();
      } else if (_currentlyPlayingSource == "elevenlabs") {
        await _audioPlayer.stop();
      }
      _isPlaying = false;
      _currentlyPlayingSource = null;
      _handler?.onSpeechComplete();
    }
  }

  
  void dispose() {
    _audioPlayer.dispose();
  }

  
  Future<String> _getCacheFilePath(String text, String voiceId) async {
    final bytes = utf8.encode(text + voiceId);
    final digest = md5.convert(bytes);
    final String filename = "elevenlabs_${digest.toString()}.mp3";

    final Directory docDir = await getApplicationDocumentsDirectory();
    final Directory cacheDir = Directory("${docDir.path}/elevenlabs_cache");
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    return "${cacheDir.path}/$filename";
  }

  
  Future<File?> _getCachedOrFetchAudio(String text, String apiKey, String voiceId) async {
    final String path = await _getCacheFilePath(text, voiceId);
    final File file = File(path);

    if (await file.exists() && await file.length() > 0) {
      if (kDebugMode) {
        print("Playing from cache: $path");
      }
      return file;
    }

    if (kDebugMode) {
      print("Fetching remote audio from ElevenLabs...");
    }

    final String url = "https://api.elevenlabs.io/v1/text-to-speech/$voiceId";
    final response = await http.post(
      Uri.parse(url),
      headers: {
        "xi-api-key": apiKey,
        "Content-Type": "application/json",
        "accept": "audio/mpeg",
      },
      body: jsonEncode({
        "text": text,
        "model_id": "eleven_monolingual_v1",
        "voice_settings": {
          "stability": 0.5,
          "similarity_boost": 0.75,
        }
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final bytes = response.bodyBytes;
      await file.writeAsBytes(bytes);
      return file;
    } else {
      String errMsg = "HTTP ${response.statusCode}";
      try {
        final errJson = jsonDecode(response.body);
        if (errJson != null && errJson['detail'] != null) {
          errMsg = errJson['detail']['message'] ?? errMsg;
        }
      } catch (_) {}
      throw Exception(errMsg);
    }
  }

  
  Future<void> clearCache() async {
    try {
      final Directory docDir = await getApplicationDocumentsDirectory();
      final Directory cacheDir = Directory("${docDir.path}/elevenlabs_cache");
      if (await cacheDir.exists()) {
        await cacheDir.delete(recursive: true);
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error clearing cache: $e");
      }
    }
  }
}
