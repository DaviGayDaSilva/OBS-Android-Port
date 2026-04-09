import 'package:flutter/foundation.dart';
import 'scene.dart';

/// Manages all scenes and handles scene switching with transitions
class SceneManager extends ChangeNotifier {
  final Map<String, Scene> _scenes = {};
  String? _activeSceneId;
  String? _previewSceneId;
  SceneTransition? _transition;

  List<Scene> get scenes => _scenes.values.toList()..sort((a, b) => a.order.compareTo(b.order));

  Scene? get activeScene => _activeSceneId != null ? _scenes[_activeSceneId] : null;
  Scene? get previewScene => _previewSceneId != null ? _scenes[_previewSceneId] : null;

  String? get activeSceneId => _activeSceneId;
  String? get previewSceneId => _previewSceneId;

  void addScene(Scene scene) {
    _scenes[scene.id] = scene;
    if (_activeSceneId == null) {
      _activeSceneId = scene.id;
    }
    notifyListeners();
  }

  void removeScene(String sceneId) {
    _scenes.remove(sceneId);
    if (_activeSceneId == sceneId) {
      _activeSceneId = _scenes.keys.firstOrNull;
    }
    notifyListeners();
  }

  void updateScene(Scene scene) {
    _scenes[scene.id] = scene;
    notifyListeners();
  }

  Future<void> setActiveScene(String sceneId) async {
    if (!_scenes.containsKey(sceneId)) return;

    final previousScene = activeScene;
    _activeSceneId = sceneId;

    if (_transition != null && previousScene != null) {
      await _transition!.apply(previousScene, _scenes[sceneId]!);
    }

    notifyListeners();
  }

  void setPreviewScene(String sceneId) {
    if (!_scenes.containsKey(sceneId)) return;
    _previewSceneId = sceneId;
    notifyListeners();
  }

  void setTransition(SceneTransition? transition) {
    _transition = transition;
    notifyListeners();
  }

  Scene? getScene(String sceneId) => _scenes[sceneId];

  void reorderScenes(List<String> sceneIds) {
    for (int i = 0; i < sceneIds.length; i++) {
      final scene = _scenes[sceneIds[i]];
      if (scene != null) {
        _scenes[sceneIds[i]] = scene.copyWith(order: i);
      }
    }
    notifyListeners();
  }

  void addElementToScene(String sceneId, SceneElement element) {
    final scene = _scenes[sceneId];
    if (scene == null) return;

    final updatedElements = [...scene.elements, element];
    _scenes[sceneId] = scene.copyWith(elements: updatedElements);
    notifyListeners();
  }

  void removeElementFromScene(String sceneId, String elementId) {
    final scene = _scenes[sceneId];
    if (scene == null) return;

    final updatedElements = scene.elements.where((e) => e.id != elementId).toList();
    _scenes[sceneId] = scene.copyWith(elements: updatedElements);
    notifyListeners();
  }

  void updateElementInScene(String sceneId, SceneElement element) {
    final scene = _scenes[sceneId];
    if (scene == null) return;

    final updatedElements = scene.elements.map((e) => e.id == element.id ? element : e).toList();
    _scenes[sceneId] = scene.copyWith(elements: updatedElements);
    notifyListeners();
  }

  Map<String, dynamic> toJson() {
    return {
      'scenes': scenes.map((s) => {
        'id': s.id,
        'name': s.name,
        'order': s.order,
        'elements': s.elements.map((e) => {
          'id': e.id,
          'sourceId': e.sourceId,
          'sourceType': e.sourceType,
          'transform': {
            'x': e.transform.x,
            'y': e.transform.y,
            'width': e.transform.width,
            'height': e.transform.height,
            'rotation': e.transform.rotation,
            'scaleX': e.transform.scaleX,
            'scaleY': e.transform.scaleY,
            'zIndex': e.transform.zIndex,
          },
          'volume': e.volume,
          'isMuted': e.isMuted,
          'isLocked': e.isLocked,
          'isVisible': e.isVisible,
        }).toList(),
      }).toList(),
      'activeSceneId': _activeSceneId,
      'previewSceneId': _previewSceneId,
    };
  }

  void loadFromJson(Map<String, dynamic> json) {
    _scenes.clear();
    for (final sceneData in json['scenes'] as List) {
      final elements = (sceneData['elements'] as List).map((e) => SceneElement(
        id: e['id'],
        sourceId: e['sourceId'],
        sourceType: e['sourceType'],
        transform: SceneTransform(
          x: (e['transform']['x'] as num).toDouble(),
          y: (e['transform']['y'] as num).toDouble(),
          width: (e['transform']['width'] as num).toDouble(),
          height: (e['transform']['height'] as num).toDouble(),
          rotation: (e['transform']['rotation'] as num).toDouble(),
          scaleX: (e['transform']['scaleX'] as num).toDouble(),
          scaleY: (e['transform']['scaleY'] as num).toDouble(),
          zIndex: e['transform']['zIndex'],
        ),
        volume: (e['volume'] as num).toDouble(),
        isMuted: e['isMuted'],
        isLocked: e['isLocked'],
        isVisible: e['isVisible'],
      )).toList();

      _scenes[sceneData['id']] = Scene(
        id: sceneData['id'],
        name: sceneData['name'],
        order: sceneData['order'],
        elements: elements,
      );
    }
    _activeSceneId = json['activeSceneId'];
    _previewSceneId = json['previewSceneId'];
    notifyListeners();
  }
}

abstract class SceneTransition {
  Future<void> apply(Scene from, Scene to);
}

class FadeTransition implements SceneTransition {
  final Duration duration;

  FadeTransition({this.duration = const Duration(milliseconds: 300)});

  @override
  Future<void> apply(Scene from, Scene to) async {
    await Future.delayed(duration);
  }
}

class ZoomTransition implements SceneTransition {
  final Duration duration;

  ZoomTransition({this.duration = const Duration(milliseconds: 500)});

  @override
  Future<void> apply(Scene from, Scene to) async {
    await Future.delayed(duration);
  }
}