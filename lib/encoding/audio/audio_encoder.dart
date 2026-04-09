import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Audio encoder using MediaCodec for audio encoding
class AudioEncoder {
  static final AudioEncoder _instance = AudioEncoder._internal();
  factory AudioEncoder() => _instance;
  AudioEncoder._internal();

  bool _isInitialized = false;
  bool _isEncoding = false;
  int _sampleRate = 44100;
  int _channelCount = 2;
  int _bitrate = 128000;

  MethodChannel? _channel;

  Future<void> initialize({
    int sampleRate = 44100,
    int channelCount = 2,
    int bitrate = 128000,
    String codec = 'aac',
  }) async {
    if (_isInitialized) return;

    _sampleRate = sampleRate;
    _channelCount = channelCount;
    _bitrate = bitrate;

    _channel = const MethodChannel('com.obsmobile/encoder/audio');
    await _channel!.invokeMethod('initialize', {
      'sampleRate': sampleRate,
      'channelCount': channelCount,
      'bitrate': bitrate,
      'codec': codec,
    });

    _isInitialized = true;
  }

  Future<void> startEncoding() async {
    if (!_isInitialized) return;

    await _channel?.invokeMethod('start');
    _isEncoding = true;
  }

  Future<void> stopEncoding() async {
    if (!_isEncoding) return;

    await _channel?.invokeMethod('stop');
    _isEncoding = false;
  }

  Future<void> encodeAudio(Float64List audioData, int pts) async {
    if (!_isEncoding) return;

    final bytes = Float64ListToUint8List(audioData);
    await _channel?.invokeMethod('encodeAudio', {
      'data': bytes,
      'pts': pts,
    });
  }

  Uint8List Float64ListToUint8List(Float64List list) {
    final bytes = Float64List.view(list.buffer);
    return bytes.buffer.asUint8List();
  }

  bool get isInitialized => _isInitialized;
  bool get isEncoding => _isEncoding;

  void dispose() {
    _isInitialized = false;
    _isEncoding = false;
  }
}