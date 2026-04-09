import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

/// Manages camera devices and provides camera source for streaming
class CameraManager {
  static final CameraManager _instance = CameraManager._internal();
  factory CameraManager() => _instance;
  CameraManager._internal();

  List<CameraDescription> _cameras = [];
  CameraController? _frontCamera;
  CameraController? _backCamera;
  bool _isInitialized = false;

  List<CameraDescription> get cameras => _cameras;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _cameras = await availableCameras();
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      rethrow;
    }
  }

  CameraController? getFrontCamera() => _frontCamera;
  CameraController? getBackCamera() => _backCamera;

  Future<CameraController> openCamera(CameraLensDirection direction) async {
    final camera = _cameras.firstWhere(
      (c) => c.lensDirection == direction,
      orElse: () => _cameras.first,
    );

    final controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: true,
    );

    await controller.initialize();

    if (direction == CameraLensDirection.front) {
      _frontCamera = controller;
    } else {
      _backCamera = controller;
    }

    return controller;
  }

  Future<void> switchCamera() async {
    if (_frontCamera != null && _frontCamera!.value.isInitialized) {
      await _frontCamera?.dispose();
      _frontCamera = null;
    }
    if (_backCamera != null && _backCamera!.value.isInitialized) {
      await _backCamera?.dispose();
      _backCamera = null;
    }

    final targetDirection = _frontCamera != null 
        ? CameraLensDirection.back 
        : CameraLensDirection.front;
    
    await openCamera(targetDirection);
  }

  void dispose() {
    _frontCamera?.dispose();
    _backCamera?.dispose();
    _isInitialized = false;
  }
}

/// Camera source for scene rendering
class CameraSource {
  final String id;
  final CameraLensDirection lensDirection;
  CameraController? _controller;
  bool _isActive = false;
  int _textureId = -1;

  CameraSource({
    required this.id,
    this.lensDirection = CameraLensDirection.front,
  });

  bool get isActive => _isActive;
  CameraController? get controller => _controller;
  int get textureId => _textureId;

  Future<void> initialize(CameraController controller) async {
    _controller = controller;
    _isActive = true;
  }

  void setTextureId(int textureId) {
    _textureId = textureId;
  }

  Future<void> start() async {
    if (_controller == null) return;
    await _controller?.startVideoRecording();
    _isActive = true;
  }

  Future<void> stop() async {
    if (_controller == null) return;
    await _controller?.stopVideoRecording();
    _isActive = false;
  }

  void dispose() {
    _controller?.dispose();
    _isActive = false;
  }
}