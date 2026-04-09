import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Video encoder using MediaCodec for hardware-accelerated encoding
class VideoEncoder {
  static final VideoEncoder _instance = VideoEncoder._internal();
  factory VideoEncoder() => _instance;
  VideoEncoder._internal();

  bool _isInitialized = false;
  bool _isEncoding = false;
  int _width = 1920;
  int _height = 1080;
  int _frameRate = 30;
  int _bitrate = 4500;

  MethodChannel? _channel;

  Future<void> initialize({
    int width = 1920,
    int height = 1080,
    int frameRate = 30,
    int bitrate = 4500,
    String codec = 'h264',
  }) async {
    if (_isInitialized) return;

    _width = width;
    _height = height;
    _frameRate = frameRate;
    _bitrate = bitrate;

    _channel = const MethodChannel('com.obsmobile/encoder/video');
    await _channel!.invokeMethod('initialize', {
      'width': width,
      'height': height,
      'frameRate': frameRate,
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

  Future<void> encodeFrame(Uint8List frameData, int pts) async {
    if (!_isEncoding) return;

    await _channel?.invokeMethod('encodeFrame', {
      'data': frameData,
      'pts': pts,
    });
  }

  Future<Uint8List?> getEncodedFrame() async {
    if (!_isEncoding) return null;

    try {
      final result = await _channel?.invokeMethod<Uint8List>('getFrame');
      return result;
    } catch (e) {
      return null;
    }
  }

  void setBitrate(int bitrate) {
    _bitrate = bitrate;
    _channel?.invokeMethod('setBitrate', {'bitrate': bitrate});
  }

  void setFrameRate(int frameRate) {
    _frameRate = frameRate;
    _channel?.invokeMethod('setFrameRate', {'frameRate': frameRate});
  }

  bool get isInitialized => _isInitialized;
  bool get isEncoding => _isEncoding;

  void dispose() {
    _isInitialized = false;
    _isEncoding = false;
  }
}