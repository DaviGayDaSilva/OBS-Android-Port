import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../../core/scene/scene.dart';
import '../../core/scene/scene_manager.dart';
import '../../audio/mixer/audio_mixer.dart';
import '../widgets/scene_element_widget.dart';
import '../widgets/audio_meter_widget.dart';

/// Main studio activity - professional streaming interface
class StudioActivity extends StatefulWidget {
  const StudioActivity({super.key});

  @override
  State<StudioActivity> createState() => _StudioActivityState();
}

class _StudioActivityState extends State<StudioActivity> {
  int _selectedTab = 0;
  String? _selectedSceneId;
  String? _selectedElementId;
  bool _isStreaming = false;
  bool _isRecording = false;
  bool _isPaused = false;

  @override
  void initState() {
    super.initState();
    _initializeStudio();
  }

  Future<void> _initializeStudio() async {
    final sceneManager = context.read<SceneManager>();
    if (sceneManager.scenes.isEmpty) {
      // Create default scene
      sceneManager.addScene(Scene(
        id: 'default',
        name: 'Main Scene',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with controls
            _buildTopBar(),
            // Main content area
            Expanded(
              child: Row(
                children: [
                  // Left panel - Scenes list
                  _buildScenesPanel(),
                  // Center - Preview and Editor
                  Expanded(
                    flex: 3,
                    child: _buildPreviewArea(),
                  ),
                  // Right panel - Properties
                  _buildPropertiesPanel(),
                ],
              ),
            ),
            // Bottom - Mixer and controls
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // Logo/Title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'OBS Mobile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Spacer(),
          // Stream/Record buttons
          _buildControlButton(
            icon: _isStreaming ? Icons.stop : Icons.broadcast_on_personal,
            label: _isStreaming ? 'Stop' : 'Stream',
            color: _isStreaming ? Colors.red : Colors.orange,
            onPressed: _isStreaming ? _stopStreaming : _startStreaming,
          ),
          const SizedBox(width: 8),
          _buildControlButton(
            icon: _isRecording 
                ? (_isPaused ? Icons.play_arrow : Icons.pause)
                : Icons.fiber_manual_record,
            label: _isRecording 
                ? (_isPaused ? 'Resume' : 'Pause')
                : 'Record',
            color: _isRecording ? Colors.yellow : Colors.red,
            onPressed: _isRecording 
                ? (_isPaused ? _resumeRecording : _pauseRecording)
                : _startRecording,
          ),
          const SizedBox(width: 16),
          // Settings
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white70),
            onPressed: _openSettings,
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildScenesPanel() {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        border: Border(
          right: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.layers, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                const Text(
                  'Scenes',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white70, size: 18),
                  onPressed: _addScene,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
          // Scene list
          Expanded(
            child: Consumer<SceneManager>(
              builder: (context, manager, _) {
                return ListView.builder(
                  itemCount: manager.scenes.length,
                  itemBuilder: (context, index) {
                    final scene = manager.scenes[index];
                    final isSelected = scene.id == _selectedSceneId;
                    return _buildSceneItem(scene, isSelected);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSceneItem(Scene scene, bool isSelected) {
    return InkWell(
      onTap: () => _selectScene(scene.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3A3A3A) : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected ? Colors.orange : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              scene.isVisible ? Icons.visibility : Icons.visibility_off,
              color: Colors.white60,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                scene.name,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white60, size: 16),
              onSelected: (value) => _handleSceneAction(value, scene),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'rename', child: Text('Rename')),
                const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewArea() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: Column(
        children: [
          // Preview tab bar
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF252525),
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
            ),
            child: Row(
              children: [
                _buildTabButton('Preview', 0),
                _buildTabButton('Editor', 1),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.fullscreen, color: Colors.white70, size: 18),
                  onPressed: _toggleFullscreen,
                ),
              ],
            ),
          ),
          // Preview/Editor content
          Expanded(
            child: _selectedTab == 0 ? _buildPreview() : _buildEditor(),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String label, int index) {
    final isSelected = _selectedTab == index;
    return InkWell(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? Colors.orange : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white60,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      color: const Color(0xFF0D0D0D),
      child: Consumer<SceneManager>(
        builder: (context, manager, _) {
          final scene = manager.activeScene;
          if (scene == null) {
            return const Center(
              child: Text(
                'No scene selected',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }
          return Stack(
            children: [
              // Preview background (simulated)
              Center(
                child: Container(
                  width: 640,
                  height: 360,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Stack(
                    children: scene.elements
                        .map((e) => SceneElementWidget(
                              element: e,
                              isSelected: e.id == _selectedElementId,
                              onTap: () => _selectElement(e.id),
                            ))
                        .toList(),
                  ),
                ),
              ),
              // Streaming/Recording indicator
              if (_isStreaming || _isRecording)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _isStreaming ? Colors.red : Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _isStreaming ? 'LIVE' : 'REC',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEditor() {
    return Container(
      color: const Color(0xFF0D0D0D),
      child: Consumer<SceneManager>(
        builder: (context, manager, _) {
          final scene = manager.activeScene;
          if (scene == null) {
            return const Center(
              child: Text(
                'No scene selected',
                style: TextStyle(color: Colors.white54),
              ),
            );
          }
          return Stack(
            children: [
              // Grid background
              CustomPaint(
                size: Size(double.infinity, double.infinity),
                painter: GridPainter(),
              ),
              // Draggable scene elements
              ...scene.elements.map((e) => SceneElementWidget(
                    element: e,
                    isSelected: e.id == _selectedElementId,
                    isEditable: true,
                    onTap: () => _selectElement(e.id),
                    onTransformEnd: (transform) => _updateElementTransform(e.id, transform),
                  )),
              // Add source button
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  onPressed: _addSource,
                  backgroundColor: Colors.orange,
                  child: const Icon(Icons.add),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPropertiesPanel() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF252525),
        border: Border(
          left: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Properties tab bar
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              border: Border(
                bottom: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
            ),
            child: Row(
              children: [
                _buildPropertiesTab('Sources', 0),
                _buildPropertiesTab('Filters', 1),
              ],
            ),
          ),
          Expanded(
            child: _selectedTab == 0 ? _buildSourcesList() : _buildFiltersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPropertiesTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.orange : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white60,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSourcesList() {
    return Consumer<SceneManager>(
      builder: (context, manager, _) {
        final scene = manager.activeScene;
        if (scene == null || scene.elements.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add_photo_alternate, color: Colors.white24, size: 48),
                const SizedBox(height: 8),
                const Text(
                  'No sources',
                  style: TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _addSource,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Source'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: scene.elements.length,
          itemBuilder: (context, index) {
            final element = scene.elements[index];
            final isSelected = element.id == _selectedElementId;
            return _buildSourceItem(element, isSelected);
          },
        );
      },
    );
  }

  Widget _buildSourceItem(SceneElement element, bool isSelected) {
    return InkWell(
      onTap: () => _selectElement(element.id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3A3A3A) : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected ? Colors.orange : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              _getSourceIcon(element.sourceType),
              color: Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    element.sourceType,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  Text(
                    'z-index: ${element.transform.zIndex}',
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
            ),
            // Visibility toggle
            IconButton(
              icon: Icon(
                element.isVisible ? Icons.visibility : Icons.visibility_off,
                color: Colors.white60,
                size: 16,
              ),
              onPressed: () => _toggleElementVisibility(element.id),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            // Lock toggle
            IconButton(
              icon: Icon(
                element.isLocked ? Icons.lock : Icons.lock_open,
                color: Colors.white60,
                size: 16,
              ),
              onPressed: () => _toggleElementLock(element.id),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getSourceIcon(String type) {
    switch (type) {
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

  Widget _buildFiltersList() {
    return const Center(
      child: Text(
        'No filters applied',
        style: TextStyle(color: Colors.white54),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          // Audio mixer
          Expanded(
            flex: 2,
            child: _buildAudioMixer(),
          ),
          // Right controls
          Container(
            width: 200,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Output',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                // Stats
                _buildStatRow('FPS', '30'),
                _buildStatRow('Bitrate', '4500 kbps'),
                _buildStatRow('Dropped', '0'),
                const Spacer(),
                // Quick actions
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickButton(Icons.screenshot, 'Screenshot'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildQuickButton(Icons.people, 'Audience'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioMixer() {
    return Consumer<AudioMixer>(
      builder: (context, mixer, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.equalizer, color: Colors.white70, size: 18),
                  const SizedBox(width: 8),
                  const Text(
                    'Audio Mixer',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  // Master volume
                  const Text('Master', style: TextStyle(color: Colors.white60, fontSize: 12)),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: Slider(
                      value: mixer.masterVolume,
                      min: 0,
                      max: 2,
                      onChanged: (v) => mixer.setMasterVolume(v),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: mixer.channels.length + 1, // +1 for mic
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildMixerChannel('Mic/Aux', 'mic');
                  }
                  final channel = mixer.channels[index - 1];
                  return _buildMixerChannel(channel.name, channel.id);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMixerChannel(String name, String id) {
    return Consumer<AudioMixer>(
      builder: (context, mixer, _) {
        final channel = mixer.getChannel(id);
        return Container(
          width: 80,
          padding: const EdgeInsets.all(8),
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF3A3A3A),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            children: [
              Text(
                name,
                style: const TextStyle(color: Colors.white, fontSize: 10),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: AudioMeterWidget(level: channel?.level ?? 0),
              ),
              const SizedBox(height: 8),
              Slider(
                value: channel?.volume ?? 1.0,
                min: 0,
                max: 2,
                onChanged: (v) => mixer.setChannelVolume(id, v),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(
                      channel?.isMuted == true ? Icons.volume_off : Icons.volume_up,
                      color: channel?.isMuted == true ? Colors.red : Colors.white70,
                      size: 16,
                    ),
                    onPressed: () => mixer.setChannelMuted(id, !(channel?.isMuted ?? false)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white60, fontSize: 11),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickButton(IconData icon, String label) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 14),
      label: Text(label, style: const TextStyle(fontSize: 11)),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3A3A3A),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }

  // Actions
  void _startStreaming() async {
    // Show RTMP settings dialog
    _showRtmpDialog();
  }

  void _stopStreaming() {
    setState(() => _isStreaming = false);
  }

  void _startRecording() {
    setState(() => _isRecording = true);
  }

  void _pauseRecording() {
    setState(() => _isPaused = true);
  }

  void _resumeRecording() {
    setState(() => _isPaused = false);
  }

  void _selectScene(String sceneId) {
    final manager = context.read<SceneManager>();
    manager.setActiveScene(sceneId);
    setState(() => _selectedSceneId = sceneId);
  }

  void _selectElement(String elementId) {
    setState(() => _selectedElementId = elementId);
  }

  void _addScene() {
    final manager = context.read<SceneManager>();
    final id = 'scene_${DateTime.now().millisecondsSinceEpoch}';
    manager.addScene(Scene(id: id, name: 'Scene ${manager.scenes.length + 1}'));
  }

  void _addSource() {
    _showAddSourceDialog();
  }

  void _toggleElementVisibility(String elementId) {
    final manager = context.read<SceneManager>();
    final scene = manager.activeScene;
    if (scene == null) return;

    final element = scene.elements.firstWhere((e) => e.id == elementId);
    manager.updateElementInScene(
      scene.id,
      element.copyWith(isVisible: !element.isVisible),
    );
  }

  void _toggleElementLock(String elementId) {
    final manager = context.read<SceneManager>();
    final scene = manager.activeScene;
    if (scene == null) return;

    final element = scene.elements.firstWhere((e) => e.id == elementId);
    manager.updateElementInScene(
      scene.id,
      element.copyWith(isLocked: !element.isLocked),
    );
  }

  void _updateElementTransform(String elementId, SceneTransform transform) {
    final manager = context.read<SceneManager>();
    final scene = manager.activeScene;
    if (scene == null) return;

    final element = scene.elements.firstWhere((e) => e.id == elementId);
    manager.updateElementInScene(
      scene.id,
      element.copyWith(transform: transform),
    );
  }

  void _handleSceneAction(String action, Scene scene) {
    switch (action) {
      case 'rename':
        _showRenameDialog(scene);
        break;
      case 'duplicate':
        _duplicateScene(scene);
        break;
      case 'delete':
        _deleteScene(scene.id);
        break;
    }
  }

  void _showRenameDialog(Scene scene) {
    // Show rename dialog
  }

  void _duplicateScene(Scene scene) {
    final manager = context.read<SceneManager>();
    final newId = 'scene_${DateTime.now().millisecondsSinceEpoch}';
    manager.addScene(scene.copyWith(id: newId, name: '${scene.name} (Copy)'));
  }

  void _deleteScene(String sceneId) {
    final manager = context.read<SceneManager>();
    manager.removeScene(sceneId);
  }

  void _showRtmpDialog() {
    final urlController = TextEditingController();
    final keyController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        title: const Text('Stream Settings', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: urlController,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                labelStyle: TextStyle(color: Colors.white60),
                hintText: 'rtmp://live.twitch.tv/app',
                hintStyle: TextStyle(color: Colors.white30),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: keyController,
              decoration: const InputDecoration(
                labelText: 'Stream Key',
                labelStyle: TextStyle(color: Colors.white60),
              ),
              style: const TextStyle(color: Colors.white),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _isStreaming = true);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Start Streaming'),
          ),
        ],
      ),
    );
  }

  void _showAddSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D2D),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Source',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildSourceTypeButton(Icons.screen_share, 'Screen'),
                _buildSourceTypeButton(Icons.videocam, 'Camera'),
                _buildSourceTypeButton(Icons.image, 'Image'),
                _buildSourceTypeButton(Icons.text_fields, 'Text'),
                _buildSourceTypeButton(Icons.volume_up, 'Audio'),
                _buildSourceTypeButton(Icons.add_circle, 'Counter'),
                _buildSourceTypeButton(Icons.timer, 'Timer'),
                _buildSourceTypeButton(Icons.square, 'Shape'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceTypeButton(IconData icon, String label) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.pop(context);
        _addSourceToScene(label.toLowerCase());
      },
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF3A3A3A),
        foregroundColor: Colors.white,
      ),
    );
  }

  void _addSourceToScene(String type) {
    final manager = context.read<SceneManager>();
    final scene = manager.activeScene;
    if (scene == null) return;

    final element = SceneElement(
      id: 'element_${DateTime.now().millisecondsSinceEpoch}',
      sourceId: 'source_${DateTime.now().millisecondsSinceEpoch}',
      sourceType: type,
      transform: SceneTransform(x: 100, y: 100, width: 320, height: 180, zIndex: scene.elements.length),
    );

    manager.addElementToScene(scene.id, element);
  }

  void _toggleFullscreen() {
    // Toggle fullscreen mode
  }

  void _openSettings() {
    // Open settings
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.05)
      ..strokeWidth = 1;

    const gridSize = 20.0;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}