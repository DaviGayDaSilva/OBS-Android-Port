import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';

/// RTMP client for streaming to YouTube, Twitch, or custom RTMP servers
class RtmpClient {
  static final RtmpClient _instance = RtmpClient._internal();
  factory RtmpClient() => _instance;
  RtmpClient._internal();

  bool _isConnected = false;
  bool _isStreaming = false;
  String? _currentUrl;
  String? _streamKey;

  MethodChannel? _channel;

  final _connectionController = StreamController<RtmpState>.broadcast();
  Stream<RtmpState> get connectionStream => _connectionController.stream;

  bool get isConnected => _isConnected;
  bool get isStreaming => _isStreaming;

  Future<bool> connect(String url, String streamKey) async {
    if (_isConnected) return true;

    _channel = const MethodChannel('com.obsmobile/rtmp');
    _currentUrl = url;
    _streamKey = streamKey;

    try {
      final result = await _channel!.invokeMethod<bool>('connect', {
        'url': url,
        'streamKey': streamKey,
      });
      _isConnected = result ?? false;
      _connectionController.add(RtmpState.connected);
      return _isConnected;
    } catch (e) {
      _connectionController.add(RtmpState.error);
      return false;
    }
  }

  Future<void> disconnect() async {
    if (!_isConnected) return;

    try {
      await _channel?.invokeMethod('disconnect');
    } finally {
      _isConnected = false;
      _isStreaming = false;
      _connectionController.add(RtmpState.disconnected);
    }
  }

  Future<void> startStreaming() async {
    if (!_isConnected) return;

    await _channel?.invokeMethod('startPublishing');
    _isStreaming = true;
    _connectionController.add(RtmpState.publishing);
  }

  Future<void> stopStreaming() async {
    if (!_isStreaming) return;

    await _channel?.invokeMethod('stopPublishing');
    _isStreaming = false;
  }

  Future<void> sendVideoFrame(Uint8List data, int pts, int dts) async {
    if (!_isStreaming) return;

    await _channel?.invokeMethod('sendVideoFrame', {
      'data': data,
      'pts': pts,
      'dts': dts,
    });
  }

  Future<void> sendAudioFrame(Uint8List data, int pts) async {
    if (!_isStreaming) return;

    await _channel?.invokeMethod('sendAudioFrame', {
      'data': data,
      'pts': pts,
    });
  }

  void dispose() {
    disconnect();
    _connectionController.close();
  }
}

enum RtmpState {
  disconnected,
  connecting,
  connected,
  publishing,
  error,
}

/// RTMP streamer that manages the streaming session
class RtmpStreamer {
  final RtmpClient _client = RtmpClient();

  bool _isActive = false;
  int _droppedFrames = 0;
  int _totalBytesSent = 0;

  bool get isActive => _isActive;
  int get droppedFrames => _droppedFrames;
  int get totalBytesSent => _totalBytesSent;

  Stream<RtmpState> get stateStream => _client.connectionStream;

  Future<bool> startStream(String url, String streamKey) async {
    final connected = await _client.connect(url, streamKey);
    if (!connected) return false;

    await _client.startStreaming();
    _isActive = true;
    return true;
  }

  Future<void> stopStream() async {
    await _client.stopStreaming();
    await _client.disconnect();
    _isActive = false;
  }

  void onFrameSent(int size) {
    _totalBytesSent += size;
  }

  void onFrameDropped() {
    _droppedFrames++;
  }

  void dispose() {
    _client.dispose();
  }
}