import 'dart:async';
import 'package:flutter/foundation.dart';

/// Audio mixer for controlling audio levels from multiple sources
class AudioMixer extends ChangeNotifier {
  final Map<String, AudioChannel> _channels = {};
  bool _isEnabled = true;
  double _masterVolume = 1.0;

  List<AudioChannel> get channels => _channels.values.toList();
  bool get isEnabled => _isEnabled;
  double get masterVolume => _masterVolume;

  void addChannel(String id, String name) {
    _channels[id] = AudioChannel(id: id, name: name);
    notifyListeners();
  }

  void removeChannel(String id) {
    _channels.remove(id);
    notifyListeners();
  }

  AudioChannel? getChannel(String id) => _channels[id];

  void setChannelVolume(String id, double volume) {
    final channel = _channels[id];
    if (channel != null) {
      _channels[id] = channel.copyWith(volume: volume.clamp(0.0, 2.0));
      notifyListeners();
    }
  }

  void setChannelMuted(String id, bool muted) {
    final channel = _channels[id];
    if (channel != null) {
      _channels[id] = channel.copyWith(isMuted: muted);
      notifyListeners();
    }
  }

  void setChannelSolo(String id, bool solo) {
    for (final entry in _channels.entries) {
      if (entry.key == id) {
        _channels[entry.key] = entry.value.copyWith(isSolo: solo);
      } else {
        _channels[entry.key] = entry.value.copyWith(isSolo: false);
      }
    }
    notifyListeners();
  }

  void setMasterVolume(double volume) {
    _masterVolume = volume.clamp(0.0, 2.0);
    notifyListeners();
  }

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    notifyListeners();
  }

  double getMixedLevel() {
    if (!_isEnabled) return 0.0;

    double totalLevel = 0.0;
    int activeChannels = 0;

    for (final channel in _channels.values) {
      if (!channel.isMuted && channel.volume > 0) {
        totalLevel += channel.level * channel.volume;
        activeChannels++;
      }
    }

    if (activeChannels == 0) return 0.0;
    return (totalLevel / activeChannels) * _masterVolume;
  }

  void dispose() {
    _channels.clear();
    super.dispose();
  }
}

class AudioChannel extends ChangeNotifier {
  final String id;
  final String name;
  double volume;
  double level;
  bool isMuted;
  bool isSolo;
  bool isMonitoring;

  AudioChannel({
    required this.id,
    required this.name,
    this.volume = 1.0,
    this.level = 0.0,
    this.isMuted = false,
    this.isSolo = false,
    this.isMonitoring = false,
  });

  AudioChannel copyWith({
    String? id,
    String? name,
    double? volume,
    double? level,
    bool? isMuted,
    bool? isSolo,
    bool? isMonitoring,
  }) {
    return AudioChannel(
      id: id ?? this.id,
      name: name ?? this.name,
      volume: volume ?? this.volume,
      level: level ?? this.level,
      isMuted: isMuted ?? this.isMuted,
      isSolo: isSolo ?? this.isSolo,
      isMonitoring: isMonitoring ?? this.isMonitoring,
    );
  }

  void updateLevel(double newLevel) {
    level = newLevel;
    notifyListeners();
  }
}