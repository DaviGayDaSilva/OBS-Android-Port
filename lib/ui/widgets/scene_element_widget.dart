import 'package:flutter/material.dart';
import '../../core/scene/scene.dart';

/// Widget for rendering and interacting with scene elements in the editor
class SceneElementWidget extends StatefulWidget {
  final SceneElement element;
  final bool isSelected;
  final bool isEditable;
  final VoidCallback? onTap;
  final Function(SceneTransform)? onTransformEnd;

  const SceneElementWidget({
    super.key,
    required this.element,
    this.isSelected = false,
    this.isEditable = false,
    this.onTap,
    this.onTransformEnd,
  });

  @override
  State<SceneElementWidget> createState() => _SceneElementWidgetState();
}

class _SceneElementWidgetState extends State<SceneElementWidget> {
  late SceneTransform _transform;
  bool _isDragging = false;
  bool _isResizing = false;

  @override
  void initState() {
    super.initState();
    _transform = widget.element.transform;
  }

  @override
  void didUpdateWidget(SceneElementWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.element.transform != widget.element.transform) {
      _transform = widget.element.transform;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _transform.x,
      top: _transform.y,
      child: GestureDetector(
        onTap: widget.onTap,
        onPanStart: widget.isEditable ? _onDragStart : null,
        onPanUpdate: widget.isEditable ? _onDragUpdate : null,
        onPanEnd: widget.isEditable ? _onDragEnd : null,
        child: Transform.rotate(
          angle: _transform.rotation * 3.14159 / 180,
          child: Transform.scale(
            scaleX: _transform.scaleX,
            scaleY: _transform.scaleY,
            child: Container(
              width: _transform.width,
              height: _transform.height,
              decoration: BoxDecoration(
                border: widget.isSelected
                    ? Border.all(color: Colors.orange, width: 2)
                    : Border.all(color: Colors.transparent, width: 2),
                color: _getSourceColor().withOpacity(0.3),
              ),
              child: Stack(
                children: [
                  // Content
                  Center(
                    child: _buildContent(),
                  ),
                  // Resize handles (when selected and editable)
                  if (widget.isSelected && widget.isEditable)
                    ..._buildResizeHandles(),
                  // Lock indicator
                  if (widget.element.isLocked)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Icon(
                        Icons.lock,
                        color: Colors.white.withOpacity(0.7),
                        size: 16,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getSourceColor() {
    switch (widget.element.sourceType) {
      case 'screen':
        return Colors.blue;
      case 'camera':
        return Colors.green;
      case 'image':
        return Colors.purple;
      case 'text':
        return Colors.orange;
      case 'audio':
        return Colors.cyan;
      case 'counter':
        return Colors.pink;
      case 'timer':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  Widget _buildContent() {
    return Icon(
      _getSourceIcon(),
      color: Colors.white.withOpacity(0.7),
      size: 32,
    );
  }

  IconData _getSourceIcon() {
    switch (widget.element.sourceType) {
      case 'screen':
        return Icons.screen_share;
      case 'camera':
        return Icons.videocam;
      case 'image':
        return Icons.image;
      case 'text':
        return Icons.text_fields;
      case 'audio':
        return Icons.volume_up;
      case 'counter':
        return Icons.add_circle;
      case 'timer':
        return Icons.timer;
      default:
        return Icons.layers;
    }
  }

  List<Widget> _buildResizeHandles() {
    const handleSize = 12.0;
    return [
      // Top-left
      Positioned(
        top: -handleSize / 2,
        left: -handleSize / 2,
        child: _buildHandle(handleSize),
      ),
      // Top-right
      Positioned(
        top: -handleSize / 2,
        right: -handleSize / 2,
        child: _buildHandle(handleSize),
      ),
      // Bottom-left
      Positioned(
        bottom: -handleSize / 2,
        left: -handleSize / 2,
        child: _buildHandle(handleSize),
      ),
      // Bottom-right
      Positioned(
        bottom: -handleSize / 2,
        right: -handleSize / 2,
        child: _buildHandle(handleSize),
      ),
    ];
  }

  Widget _buildHandle(double size) {
    return GestureDetector(
      onPanStart: (details) {
        _isResizing = true;
      },
      onPanUpdate: (details) {
        // Handle resize
      },
      onPanEnd: (details) {
        _isResizing = false;
        widget.onTransformEnd?.call(_transform);
      },
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.orange,
          border: Border.all(color: Colors.white, width: 1),
        ),
      ),
    );
  }

  void _onDragStart(DragStartDetails details) {
    if (widget.element.isLocked) return;
    _isDragging = true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (widget.element.isLocked || !_isDragging) return;
    setState(() {
      _transform = _transform.copyWith(
        x: _transform.x + details.delta.dx,
        y: _transform.y + details.delta.dy,
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (widget.element.isLocked || !_isDragging) return;
    _isDragging = false;
    widget.onTransformEnd?.call(_transform);
  }
}