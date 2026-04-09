import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Audio recorder using AudioRecord API for capturing microphone audio
class AudioRecorder {
  static final AudioRecorder _instance = AudioRecorder._internal();
  factory AudioRecorder() => _instance;
  AudioRecorder._internal();

  bool _isRecording = false;
  int _sampleRate = 44100;
  int _channelConfig = 1; // Mono
  int _audioFormat = 16; // 16-bit

  final _audioController = StreamController<Float64List>.broadcast();
  Stream<Float64List> get audioStream => _audioController.stream;

  bool get isRecording => _isRecording;
  int get sampleRate => _sampleRate;
  int get channelConfig => _channelConfig;

  Future<bool> requestPermission() async {
    try {
      const platform = MethodChannel('com.obsmobile/audio');
      final result = await platform.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<void> startRecording({
    int sampleRate = 44100,
    int channelConfig = 1,
    int audioFormat = 16,
  }) async {
    if (_isRecording) return;

    _sampleRate = sampleRate;
    _channelConfig = channelConfig;
    _audioFormat = audioFormat;

    try {
      const platform = MethodChannel('com.obsmobile/audio');
      await platform.invokeMethod('startRecording', {
        'sampleRate': sampleRate,
        'channelConfig': channelConfig,
        'audioFormat': audioFormat,
      });
      _isRecording = true;
    } catch (e) {
      _isRecording = false;
      rethrow;
    }
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    try {
      const platform = MethodChannel('com.obsmobile/audio');
      await platform.invokeMethod('stopRecording');
    } finally {
      _isRecording = false;
    }
  }

  void onAudioData(Float64List audioData) {
    if (_isRecording) {
      _audioController.add(audioData);
    }
  }

  void dispose() {
    _audioController.close();
  }
}

/// Audio capture from microphone
class AudioCapture {
  final String id;
  bool _isCapturing = false;
  double _volume = 1.0;
  bool _isMuted = false;

  AudioRecorder _recorder = AudioRecorder();

  AudioCapture({required this.id});

  bool get isCapturing => _isCapturing;
  double get volume => _volume;
  bool get isMuted => _isMuted;
  Stream<Float64List> get audioStream => _recorder.audioStream;

  Future<void> startCapture() async {
    if (_isCapturing) return;

    await _recorder.startRecording();
    _isCapturing = true;
  }

  Future<void> stopCapture() async {
    if (!_isCapturing) return;

    await _recorder.stopRecording();
    _isCapturing = false;
  }

  void setVolume(double volume) {
    _volume = volume.clamp(0.0, 2.0);
  }

  void setMuted(bool muted) {
    _isMuted = muted;
  }

  void dispose() {
    stopCapture();
  }
}