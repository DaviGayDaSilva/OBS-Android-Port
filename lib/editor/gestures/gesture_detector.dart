import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Gesture detector for drag, resize, and rotate operations on scene elements
class OBSGestureDetector {
  final Function(DragUpdateDetails)? onPan;
  final Function(ScaleUpdateDetails)? onScale;
  final Function(TapDownDetails)? onTapDown;
  final Function(TapDownDetails)? onDoubleTapDown;

  OBSGestureDetector({
    this.onPan,
    this.onScale,
    this.onTapDown,
    this.onDoubleTapDown,
  });

  Widget wrap(Widget child) {
    return GestureDetector(
      onPanUpdate: onPan,
      onScaleUpdate: onScale,
      onTapDown: onTapDown,
      onDoubleTapDown: onDoubleTapDown,
      child: child,
    );
  }
}

/// Handles drag operations for moving scene elements
class DragController {
  Offset _startPosition = Offset.zero;
  Offset _currentPosition = Offset.zero;
  bool _isDragging = false;

  Offset get position => _currentPosition;
  bool get isDragging => _isDragging;

  void onDragStart(DragStartDetails details) {
    _startPosition = details.localPosition;
    _currentPosition = details.localPosition;
    _isDragging = true;
  }

  void onDragUpdate(DragUpdateDetails details) {
    _currentPosition = details.localPosition;
  }

  void onDragEnd(DragEndDetails details) {
    _isDragging = false;
  }

  Offset getDelta() {
    return _currentPosition - _startPosition;
  }

  void reset() {
    _startPosition = Offset.zero;
    _currentPosition = Offset.zero;
    _isDragging = false;
  }
}

/// Handles transform operations for scaling and rotating scene elements
class TransformController {
  double _rotation = 0.0;
  double _scale = 1.0;
  double _startRotation = 0.0;
  double _startScale = 1.0;

  double get rotation => _rotation;
  double get scale => _scale;

  void onScaleStart(ScaleStartDetails details) {
    _startRotation = _rotation;
    _startScale = _scale;
  }

  void onScaleUpdate(ScaleUpdateDetails details) {
    _rotation = _startRotation + details.rotation;
    _scale = (_startScale * details.scale).clamp(0.1, 5.0);
  }

  void onScaleEnd(ScaleEndDetails details) {
    // Keep final values
  }

  void setRotation(double rotation) {
    _rotation = rotation;
  }

  void setScale(double scale) {
    _scale = scale.clamp(0.1, 5.0);
  }

  void reset() {
    _rotation = 0.0;
    _scale = 1.0;
    _startRotation = 0.0;
    _startScale = 1.0;
  }
}

/// Handles snapping for alignment to other elements and edges
class SnapSystem {
  final List<Rect> _snapTargets = [];
  final double _snapThreshold = 10.0;
  final double _centerSnapThreshold = 5.0;

  void addSnapTarget(Rect target) {
    _snapTargets.add(target);
  }

  void removeSnapTarget(Rect target) {
    _snapTargets.remove(target);
  }

  void clearSnapTargets() {
    _snapTargets.clear();
  }

  Offset? getSnappedPosition(Offset position, Size elementSize) {
    final elementRect = Rect.fromLTWH(
      position.dx,
      position.dy,
      elementSize.width,
      elementSize.height,
    );

    Offset snappedOffset = position;

    // Snap to edges
    for (final target in _snapTargets) {
      // Left edge
      if ((elementRect.left - target.left).abs() < _snapThreshold) {
        snappedOffset = Offset(target.left, snappedOffset.dy);
      }
      // Right edge
      if ((elementRect.right - target.right).abs() < _snapThreshold) {
        snappedOffset = Offset(target.right - elementRect.width, snappedOffset.dy);
      }
      // Top edge
      if ((elementRect.top - target.top).abs() < _snapThreshold) {
        snappedOffset = Offset(snappedOffset.dx, target.top);
      }
      // Bottom edge
      if ((elementRect.bottom - target.bottom).abs() < _snapThreshold) {
        snappedOffset = Offset(snappedOffset.dx, target.bottom - elementRect.height);
      }

      // Center snap
      final elementCenter = elementRect.center;
      final targetCenter = target.center;

      if ((elementCenter.dx - targetCenter.dx).abs() < _centerSnapThreshold) {
        snappedOffset = Offset(targetCenter.dx - elementSize.width / 2, snappedOffset.dy);
      }
      if ((elementCenter.dy - targetCenter.dy).abs() < _centerSnapThreshold) {
        snappedOffset = Offset(snappedOffset.dx, targetCenter.dy - elementSize.height / 2);
      }
    }

    return snappedOffset;
  }

  Alignment? getSnapGuide(Offset position, Size elementSize) {
    final elementRect = Rect.fromLTWH(
      position.dx,
      position.dy,
      elementSize.width,
      elementSize.height,
    );

    Alignment? guide;

    for (final target in _snapTargets) {
      // Check for center alignment
      if ((elementRect.center.dx - target.center.dx).abs() < _centerSnapThreshold) {
        guide = Alignment.center;
      }
      if ((elementRect.center.dy - target.center.dy).abs() < _centerSnapThreshold) {
        guide = Alignment.center;
      }
    }

    return guide;
  }
}

class Alignment {
  final double x;
  final double y;

  const Alignment(this.x, this.y);

  static const Alignment center = Alignment(0, 0);
  static const Alignment topCenter = Alignment(0, -1);
  static const Alignment bottomCenter = Alignment(0, 1);
  static const Alignment centerLeft = Alignment(-1, 0);
  static const Alignment centerRight = Alignment(1, 0);
}