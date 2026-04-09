import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';

/// MP4 muxer using MediaMuxer for local recording
class Mp4Muxer {
  static final Mp4Muxer _instance = Mp4Muxer._internal();
  factory Mp4Muxer() => _instance;
  Mp4Muxer._internal();

  bool _isInitialized = false;
  bool _isRecording = false;
  bool _isPaused = false;
  String? _outputPath;

  MethodChannel? _channel;

  final _stateController = StreamController<MuxerState>.broadcast();
  Stream<MuxerState> get stateStream => _stateController.stream;

  bool get isInitialized => _isInitialized;
  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  String? get outputPath => _outputPath;

  Future<void> initialize({
    required String outputPath,
    int videoWidth = 1920,
    int videoHeight = 1080,
    int videoBitrate = 4500000,
    int audioSampleRate = 44100,
    int audioChannels = 2,
    int audioBitrate = 128000,
  }) async {
    if (_isInitialized) return;

    _outputPath = outputPath;

    _channel = const MethodChannel('com.obsmobile/muxer');
    await _channel!.invokeMethod('initialize', {
      'outputPath': outputPath,
      'videoWidth': videoWidth,
      'videoHeight': videoHeight,
      'videoBitrate': videoBitrate,
      'audioSampleRate': audioSampleRate,
      'audioChannels': audioChannels,
      'audioBitrate': audioBitrate,
    });

    _isInitialized = true;
  }

  Future<void> startRecording() async {
    if (!_isInitialized) return;

    await _channel?.invokeMethod('start');
    _isRecording = true;
    _stateController.add(MuxerState.recording);
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    await _channel?.invokeMethod('stop');
    _isRecording = false;
    _stateController.add(MuxerState.stopped);
  }

  Future<void> pauseRecording() async {
    if (!_isRecording || _isPaused) return;

    await _channel?.invokeMethod('pause');
    _isPaused = true;
    _stateController.add(MuxerState.paused);
  }

  Future<void> resumeRecording() async {
    if (!_isPaused) return;

    await _channel?.invokeMethod('resume');
    _isPaused = false;
    _stateController.add(MuxerState.recording);
  }

  Future<void> addVideoTrack({
    required int width,
    required int height,
    required int bitrate,
    required String codec,
  }) async {
    if (!_isInitialized) return;

    await _channel?.invokeMethod('addVideoTrack', {
      'width': width,
      'height': height,
      'bitrate': bitrate,
      'codec': codec,
    });
  }

  Future<void> addAudioTrack({
    required int sampleRate,
    required int channels,
    required int bitrate,
    required String codec,
  }) async {
    if (!_isInitialized) return;

    await _channel?.invokeMethod('addAudioTrack', {
      'sampleRate': sampleRate,
      'channels': channels,
      'bitrate': bitrate,
      'codec': codec,
    });
  }

  Future<void> writeVideoSample(Uint8List data, int pts, int dts) async {
    if (!_isRecording) return;

    await _channel?.invokeMethod('writeVideoSample', {
      'data': data,
      'pts': pts,
      'dts': dts,
    });
  }

  Future<void> writeAudioSample(Uint8List data, int pts) async {
    if (!_isRecording) return;

    await _channel?.invokeMethod('writeAudioSample', {
      'data': data,
      'pts': pts,
    });
  }

  void dispose() {
    _isInitialized = false;
    _isRecording = false;
    _isPaused = false;
    _stateController.close();
  }
}

enum MuxerState {
  idle,
  recording,
  paused,
  stopped,
  error,
}