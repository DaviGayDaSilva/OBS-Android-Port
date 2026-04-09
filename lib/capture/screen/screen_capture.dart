import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';

/// Handles screen capture using Android MediaProjection API.
/// Captures device screen content as video frames.
class ScreenCapture {
  static final ScreenCapture _instance = ScreenCapture._internal();
  factory ScreenCapture() => _instance;
  ScreenCapture._internal();

  bool _isCapturing = false;
  int _width = 1920;
  int _height = 1080;
  int _frameRate = 30;

  final _frameController = StreamController<ui.Image>.broadcast();
  Stream<ui.Image> get frameStream => _frameController.stream;

  bool get isCapturing => _isCapturing;

  Future<bool> requestPermission() async {
    try {
      const platform = MethodChannel('com.obsmobile/screen_capture');
      final result = await platform.invokeMethod<bool>('requestPermission');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  Future<void> startCapture({
    int width = 1920,
    int height = 1080,
    int frameRate = 30,
    int dpi = 0,
  }) async {
    if (_isCapturing) return;

    _width = width;
    _height = height;
    _frameRate = frameRate;

    try {
      const platform = MethodChannel('com.obsmobile/screen_capture');
      await platform.invokeMethod('startCapture', {
        'width': width,
        'height': height,
        'frameRate': frameRate,
        'dpi': dpi,
      });
      _isCapturing = true;
    } catch (e) {
      _isCapturing = false;
      rethrow;
    }
  }

  Future<void> stopCapture() async {
    if (!_isCapturing) return;

    try {
      const platform = MethodChannel('com.obsmobile/screen_capture');
      await platform.invokeMethod('stopCapture');
    } finally {
      _isCapturing = false;
    }
  }

  void onFrameReceived(dynamic image) {
    if (image is ui.Image) {
      _frameController.add(image);
    }
  }

  void dispose() {
    _frameController.close();
  }
}

/// Encoder for screen capture that compresses frames for streaming/recording
class ScreenEncoder {
  bool _isEncoding = false;
  int _bitrate = 4500;

  Future<void> initialize({
    int width = 1920,
    int height = 1080,
    int frameRate = 30,
    int bitrate = 4500,
  }) async {
    _bitrate = bitrate;
    _isEncoding = true;
  }

  Future<Uint8List> encodeFrame(ui.Image image) async {
    // Encode frame using MediaCodec
    return Uint8List(0);
  }

  void stop() {
    _isEncoding = false;
  }

  void dispose() {
    _isEncoding = false;
  }
}