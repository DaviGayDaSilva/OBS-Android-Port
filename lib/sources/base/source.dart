import 'package:equatable/equatable.dart';

/// Base source class for all scene sources
class Source extends Equatable {
  final String id;
  final String name;
  final SourceType type;
  final bool isVisible;
  final double volume;
  final bool isMuted;

  const Source({
    required this.id,
    required this.name,
    required this.type,
    this.isVisible = true,
    this.volume = 1.0,
    this.isMuted = false,
  });

  Source copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
  }) {
    return Source(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      isVisible: isVisible ?? this.isVisible,
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
    );
  }

  @override
  List<Object?> get props => [id, name, type, isVisible, volume, isMuted];
}

enum SourceType {
  screen,
  camera,
  image,
  text,
  audio,
  counter,
  timer,
  shape,
  browser,
}

/// Extension for source type display names
extension SourceTypeExtension on SourceType {
  String get displayName {
    switch (this) {
      case SourceType.screen:
        return 'Screen Capture';
      case SourceType.camera:
        return 'Camera';
      case SourceType.image:
        return 'Image';
      case SourceType.text:
        return 'Text';
      case SourceType.audio:
        return 'Audio';
      case SourceType.counter:
        return 'Counter';
      case SourceType.timer:
        return 'Timer';
      case SourceType.shape:
        return 'Shape';
      case SourceType.browser:
        return 'Browser';
    }
  }

  String get iconName {
    switch (this) {
      case SourceType.screen:
        return 'screen';
      case SourceType.camera:
        return 'camera';
      case SourceType.image:
        return 'image';
      case SourceType.text:
        return 'text_fields';
      case SourceType.audio:
        return 'volume_up';
      case SourceType.counter:
        return 'add_circle';
      case SourceType.timer:
        return 'timer';
      case SourceType.shape:
        return 'square';
      case SourceType.browser:
        return 'web';
    }
  }
}

/// Source transform for positioning and scaling
class SourceTransform extends Equatable {
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final int zIndex;
  final Alignment alignment;

  const SourceTransform({
    this.x = 0,
    this.y = 0,
    this.width = 100,
    this.height = 100,
    this.rotation = 0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.zIndex = 0,
    this.alignment = Alignment.center,
  });

  SourceTransform copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? scaleX,
    double? scaleY,
    int? zIndex,
    Alignment? alignment,
  }) {
    return SourceTransform(
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      scaleX: scaleX ?? this.scaleX,
      scaleY: scaleY ?? this.scaleY,
      zIndex: zIndex ?? this.zIndex,
      alignment: alignment ?? this.alignment,
    );
  }

  @override
  List<Object?> get props => [x, y, width, height, rotation, scaleX, scaleY, zIndex, alignment];
}

class Alignment {
  final double x;
  final double y;

  const Alignment(this.x, this.y);

  static const Alignment topLeft = Alignment(-1.0, -1.0);
  static const Alignment topCenter = Alignment(0.0, -1.0);
  static const Alignment topRight = Alignment(1.0, -1.0);
  static const Alignment centerLeft = Alignment(-1.0, 0.0);
  static const Alignment center = Alignment(0.0, 0.0);
  static const Alignment centerRight = Alignment(1.0, 0.0);
  static const Alignment bottomLeft = Alignment(-1.0, 1.0);
  static const Alignment bottomCenter = Alignment(0.0, 1.0);
  static const Alignment bottomRight = Alignment(1.0, 1.0);
}