import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Virtual source for creating overlays, text, images, and dynamic content
class VirtualSource {
  final String id;
  final VirtualSourceType type;
  bool _isVisible = true;
  int _textureId = -1;
  
  // Source-specific data
  String? _text;
  String? _imagePath;
  double _fontSize = 24.0;
  int _textColor = 0xFFFFFFFF;
  double _counterValue = 0.0;
  DateTime? _timerStartTime;
  bool _timerRunning = false;

  VirtualSource({
    required this.id,
    required this.type,
  });

  bool get isVisible => _isVisible;
  int get textureId => _textureId;
  String? get text => _text;
  String? get imagePath => _imagePath;
  double get fontSize => _fontSize;
  int get textColor => _textColor;
  double get counterValue => _counterValue;
  DateTime? get timerStartTime => _timerStartTime;
  bool get timerRunning => _timerRunning;

  void setTextureId(int textureId) {
    _textureId = textureId;
  }

  void setVisible(bool visible) {
    _isVisible = visible;
  }

  // Text source methods
  void setText(String text) {
    _text = text;
  }

  void setFontSize(double size) {
    _fontSize = size;
  }

  void setTextColor(int color) {
    _textColor = color;
  }

  // Image source methods
  void setImagePath(String path) {
    _imagePath = path;
  }

  // Counter source methods
  void setCounterValue(double value) {
    _counterValue = value;
  }

  void incrementCounter() {
    _counterValue++;
  }

  void decrementCounter() {
    _counterValue--;
  }

  void resetCounter() {
    _counterValue = 0;
  }

  // Timer source methods
  void startTimer() {
    _timerStartTime = DateTime.now();
    _timerRunning = true;
  }

  void stopTimer() {
    _timerRunning = false;
  }

  void resetTimer() {
    _timerStartTime = null;
    _timerRunning = false;
  }

  Duration? getElapsedTime() {
    if (_timerStartTime == null) return null;
    return DateTime.now().difference(_timerStartTime!);
  }

  Future<ui.Image> render() async {
    // Render virtual source to image based on type
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    switch (type) {
      case VirtualSourceType.text:
        _renderText(canvas);
        break;
      case VirtualSourceType.image:
        await _renderImage(canvas);
        break;
      case VirtualSourceType.counter:
        _renderCounter(canvas);
        break;
      case VirtualSourceType.timer:
        _renderTimer(canvas);
        break;
      default:
        break;
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(1920, 1080);
    return image;
  }

  void _renderText(Canvas canvas) {
    if (_text == null) return;
    final textPainter = TextPainter(
      text: TextSpan(
        text: _text,
        style: TextStyle(
          color: Color(_textColor),
          fontSize: _fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset.zero);
  }

  Future<void> _renderImage(Canvas canvas) async {
    if (_imagePath == null) return;
    // Load and draw image
  }

  void _renderCounter(Canvas canvas) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: _counterValue.toStringAsFixed(0),
        style: TextStyle(
          color: Color(_textColor),
          fontSize: _fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset.zero);
  }

  void _renderTimer(Canvas canvas) {
    final elapsed = getElapsedTime();
    if (elapsed == null) return;

    final minutes = elapsed.inMinutes.toString().padLeft(2, '0');
    final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    final millis = ((elapsed.inMilliseconds % 1000) ~/ 10).toString().padLeft(2, '0');

    final textPainter = TextPainter(
      text: TextSpan(
        text: '$minutes:$seconds:$millis',
        style: TextStyle(
          color: Color(_textColor),
          fontSize: _fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset.zero);
  }

  void dispose() {
    // Clean up resources
  }
}

enum VirtualSourceType {
  text,
  image,
  counter,
  timer,
  shape,
  webView,
}