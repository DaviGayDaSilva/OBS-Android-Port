import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

/// Core engine that manages the entire OBS Mobile streaming/recording pipeline.
/// Coordinates rendering, encoding, and output streaming.
class OBSCoreEngine {
  static final OBSCoreEngine _instance = OBSCoreEngine._internal();
  factory OBSCoreEngine() => _instance;
  OBSCoreEngine._internal();

  bool _isInitialized = false;
  bool _isStreaming = false;
  bool _isRecording = false;
  bool _isPaused = false;

  late EngineLoop _engineLoop;
  late Compositor _compositor;
  late RenderPipeline _renderPipeline;

  final _stateController = StreamController<EngineState>.broadcast();
  Stream<EngineState> get stateStream => _stateController.stream;

  EngineState get currentState => EngineState(
        isInitialized: _isInitialized,
        isStreaming: _isStreaming,
        isRecording: _isRecording,
        isPaused: _isPaused,
      );

  Future<void> initialize(EngineConfig config) async {
    if (_isInitialized) return;

    _compositor = Compositor();
    await _compositor.initialize();

    _renderPipeline = RenderPipeline(config);
    await _renderPipeline.initialize();

    _engineLoop = EngineLoop(_compositor, _renderPipeline);
    await _engineLoop.start();

    _isInitialized = true;
    _stateController.add(currentState);
  }

  Future<void> startStreaming(RtmpConfig config) async {
    if (!_isInitialized) return;

    await _renderPipeline.startRtmpStream(config);
    _isStreaming = true;
    _stateController.add(currentState);
  }

  Future<void> stopStreaming() async {
    if (!_isStreaming) return;

    await _renderPipeline.stopRtmpStream();
    _isStreaming = false;
    _stateController.add(currentState);
  }

  Future<void> startRecording(RecordingConfig config) async {
    if (!_isInitialized) return;

    await _renderPipeline.startRecording(config);
    _isRecording = true;
    _stateController.add(currentState);
  }

  Future<void> stopRecording() async {
    if (!_isRecording) return;

    await _renderPipeline.stopRecording();
    _isRecording = false;
    _stateController.add(currentState);
  }

  Future<void> pauseRecording() async {
    if (!_isRecording) return;

    await _renderPipeline.pauseRecording();
    _isPaused = true;
    _stateController.add(currentState);
  }

  Future<void> resumeRecording() async {
    if (!_isPaused) return;

    await _renderPipeline.resumeRecording();
    _isPaused = false;
    _stateController.add(currentState);
  }

  void dispose() {
    _engineLoop.stop();
    _compositor.dispose();
    _renderPipeline.dispose();
    _stateController.close();
    _isInitialized = false;
  }
}

class EngineConfig {
  final int width;
  final int height;
  final int frameRate;
  final int bitrate;
  final String preset;

  const EngineConfig({
    this.width = 1920,
    this.height = 1080,
    this.frameRate = 30,
    this.bitrate = 4500,
    this.preset = 'high',
  });
}

class RtmpConfig {
  final String url;
  final String streamKey;
  final bool useTls;

  const RtmpConfig({
    required this.url,
    required this.streamKey,
    this.useTls = false,
  });
}

class RecordingConfig {
  final String outputPath;
  final String containerFormat;
  final int videoBitrate;
  final int audioBitrate;

  const RecordingConfig({
    required this.outputPath,
    this.containerFormat = 'mp4',
    this.videoBitrate = 4500,
    this.audioBitrate = 128,
  });
}

class EngineState {
  final bool isInitialized;
  final bool isStreaming;
  final bool isRecording;
  final bool isPaused;

  const EngineState({
    required this.isInitialized,
    required this.isStreaming,
    required this.isRecording,
    required this.isPaused,
  });
}

class EngineLoop {
  final Compositor _compositor;
  final RenderPipeline _pipeline;
  Timer? _timer;
  bool _isRunning = false;

  int _targetFps = 30;
  Duration get _frameDuration => Duration(milliseconds: 1000 ~/ _targetFps);

  EngineLoop(this._compositor, this._pipeline);

  Future<void> start() async {
    if (_isRunning) return;
    _isRunning = true;
    _loop();
  }

  void _loop() {
    _timer = Timer.periodic(_frameDuration, (timer) async {
      if (!_isRunning) {
        timer.cancel();
        return;
      }
      await _tick();
    });
  }

  Future<void> _tick() async {
    final frame = await _compositor.render();
    if (frame != null) {
      await _pipeline.pushFrame(frame);
    }
  }

  void stop() {
    _isRunning = false;
    _timer?.cancel();
  }

  void setTargetFps(int fps) {
    _targetFps = fps;
  }
}

class Compositor {
  bool _isInitialized = false;

  Future<void> initialize() async {
    _isInitialized = true;
  }

  Future<Uint8List?> render() async {
    if (!_isInitialized) return null;
    return Uint8List(0);
  }

  void dispose() {
    _isInitialized = false;
  }
}

class RenderPipeline {
  final EngineConfig _config;
  bool _isInitialized = false;
  bool _isStreaming = false;
  bool _isRecording = false;
  bool _isPaused = false;

  RenderPipeline(this._config);

  Future<void> initialize() async {
    _isInitialized = true;
  }

  Future<void> startRtmpStream(RtmpConfig config) async {
    _isStreaming = true;
  }

  Future<void> stopRtmpStream() async {
    _isStreaming = false;
  }

  Future<void> startRecording(RecordingConfig config) async {
    _isRecording = true;
  }

  Future<void> stopRecording() async {
    _isRecording = false;
  }

  Future<void> pauseRecording() async {
    _isPaused = true;
  }

  Future<void> resumeRecording() async {
    _isPaused = false;
  }

  Future<void> pushFrame(Uint8List frame) async {
    // Push frame to RTMP and/or recording
  }

  void dispose() {
    _isInitialized = false;
  }
}