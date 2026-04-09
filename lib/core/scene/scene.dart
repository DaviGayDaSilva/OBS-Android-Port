import 'package:equatable/equatable.dart';

/// Represents a scene containing multiple sources/layers
class Scene extends Equatable {
  final String id;
  final String name;
  final List<SceneElement> elements;
  final bool isVisible;
  final int order;

  const Scene({
    required this.id,
    required this.name,
    this.elements = const [],
    this.isVisible = true,
    this.order = 0,
  });

  Scene copyWith({
    String? id,
    String? name,
    List<SceneElement>? elements,
    bool? isVisible,
    int? order,
  }) {
    return Scene(
      id: id ?? this.id,
      name: name ?? this.name,
      elements: elements ?? this.elements,
      isVisible: isVisible ?? this.isVisible,
      order: order ?? this.order,
    );
  }

  @override
  List<Object?> get props => [id, name, elements, isVisible, order];
}

class SceneElement extends Equatable {
  final String id;
  final String sourceId;
  final String sourceType;
  final SceneTransform transform;
  final double volume;
  final bool isMuted;
  final bool isLocked;
  final bool isVisible;

  const SceneElement({
    required this.id,
    required this.sourceId,
    required this.sourceType,
    this.transform = const SceneTransform(),
    this.volume = 1.0,
    this.isMuted = false,
    this.isLocked = false,
    this.isVisible = true,
  });

  SceneElement copyWith({
    String? id,
    String? sourceId,
    String? sourceType,
    SceneTransform? transform,
    double? volume,
    bool? isMuted,
    bool? isLocked,
    bool? isVisible,
  }) {
    return SceneElement(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      sourceType: sourceType ?? this.sourceType,
      transform: transform ?? this.transform,
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
      isLocked: isLocked ?? this.isLocked,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  @override
  List<Object?> get props => [id, sourceId, sourceType, transform, volume, isMuted, isLocked, isVisible];
}

class SceneTransform extends Equatable {
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final double scaleX;
  final double scaleY;
  final int zIndex;

  const SceneTransform({
    this.x = 0,
    this.y = 0,
    this.width = 100,
    this.height = 100,
    this.rotation = 0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.zIndex = 0,
  });

  SceneTransform copyWith({
    double? x,
    double? y,
    double? width,
    double? height,
    double? rotation,
    double? scaleX,
    double? scaleY,
    int? zIndex,
  }) {
    return SceneTransform(
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      rotation: rotation ?? this.rotation,
      scaleX: scaleX ?? this.scaleX,
      scaleY: scaleY ?? this.scaleY,
      zIndex: zIndex ?? this.zIndex,
    );
  }

  @override
  List<Object?> get props => [x, y, width, height, rotation, scaleX, scaleY, zIndex];
}

class SceneAlignment {
  final double x;
  final double y;

  const SceneAlignment(this.x, this.y);

  static const SceneAlignment topLeft = SceneAlignment(-1.0, -1.0);
  static const SceneAlignment topCenter = SceneAlignment(0.0, -1.0);
  static const SceneAlignment topRight = SceneAlignment(1.0, -1.0);
  static const SceneAlignment centerLeft = SceneAlignment(-1.0, 0.0);
  static const SceneAlignment center = SceneAlignment(0.0, 0.0);
  static const SceneAlignment centerRight = SceneAlignment(1.0, 0.0);
  static const SceneAlignment bottomLeft = SceneAlignment(-1.0, 1.0);
  static const SceneAlignment bottomCenter = SceneAlignment(0.0, 1.0);
  static const SceneAlignment bottomRight = SceneAlignment(1.0, 1.0);
}