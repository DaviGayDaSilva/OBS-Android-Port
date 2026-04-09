import 'base/source.dart';

/// Screen source for capturing device screen
class ScreenSource extends Source {
  final int captureWidth;
  final int captureHeight;
  final int frameRate;
  final int dpi;

  ScreenSource({
    required super.id,
    required super.name,
    this.captureWidth = 1920,
    this.captureHeight = 1080,
    this.frameRate = 30,
    this.dpi = 0,
  }) : super(type: SourceType.screen);

  ScreenSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    int? captureWidth,
    int? captureHeight,
    int? frameRate,
    int? dpi,
  }) {
    return ScreenSource(
      id: id ?? this.id,
      name: name ?? this.name,
      captureWidth: captureWidth ?? this.captureWidth,
      captureHeight: captureHeight ?? this.captureHeight,
      frameRate: frameRate ?? this.frameRate,
      dpi: dpi ?? this.dpi,
    );
  }
}

/// Camera source for video input
class CameraSource extends Source {
  final int cameraId;
  final bool isFrontCamera;
  final int width;
  final int height;
  final int frameRate;

  CameraSource({
    required super.id,
    required super.name,
    this.cameraId = 0,
    this.isFrontCamera = true,
    this.width = 1920,
    this.height = 1080,
    this.frameRate = 30,
  }) : super(type: SourceType.camera);

  CameraSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    int? cameraId,
    bool? isFrontCamera,
    int? width,
    int? height,
    int? frameRate,
  }) {
    return CameraSource(
      id: id ?? this.id,
      name: name ?? this.name,
      cameraId: cameraId ?? this.cameraId,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      width: width ?? this.width,
      height: height ?? this.height,
      frameRate: frameRate ?? this.frameRate,
    );
  }
}

/// Image source for displaying static images
class ImageSource extends Source {
  final String imagePath;
  final bool keepAspectRatio;
  final ImageFit fit;

  ImageSource({
    required super.id,
    required super.name,
    required this.imagePath,
    this.keepAspectRatio = true,
    this.fit = ImageFit.contain,
  }) : super(type: SourceType.image);

  ImageSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    String? imagePath,
    bool? keepAspectRatio,
    ImageFit? fit,
  }) {
    return ImageSource(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      keepAspectRatio: keepAspectRatio ?? this.keepAspectRatio,
      fit: fit ?? this.fit,
    );
  }
}

enum ImageFit {
  fill,
  contain,
  cover,
  none,
}

/// Text source for displaying text overlays
class TextSource extends Source {
  final String text;
  final String fontFamily;
  final double fontSize;
  final int textColor;
  final int backgroundColor;
  final bool bold;
  final bool italic;
  final TextAlignmentType alignment;

  TextSource({
    required super.id,
    required super.name,
    this.text = 'Text',
    this.fontFamily = 'Roboto',
    this.fontSize = 24.0,
    this.textColor = 0xFFFFFFFF,
    this.backgroundColor = 0x00000000,
    this.bold = false,
    this.italic = false,
    this.alignment = TextAlignmentType.left,
  }) : super(type: SourceType.text);

  TextSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    String? text,
    String? fontFamily,
    double? fontSize,
    int? textColor,
    int? backgroundColor,
    bool? bold,
    bool? italic,
    TextAlignmentType? alignment,
  }) {
    return TextSource(
      id: id ?? this.id,
      name: name ?? this.name,
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor ?? this.textColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      alignment: alignment ?? this.alignment,
    );
  }
}

enum TextAlignmentType {
  left,
  center,
  right,
}

/// Audio source for audio files
class AudioSource extends Source {
  final String audioPath;
  final bool loop;
  final double startPosition;

  AudioSource({
    required super.id,
    required super.name,
    required this.audioPath,
    this.loop = false,
    this.startPosition = 0,
  }) : super(type: SourceType.audio);

  AudioSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    String? audioPath,
    bool? loop,
    double? startPosition,
  }) {
    return AudioSource(
      id: id ?? this.id,
      name: name ?? this.name,
      audioPath: audioPath ?? this.audioPath,
      loop: loop ?? this.loop,
      startPosition: startPosition ?? this.startPosition,
    );
  }
}

/// Counter source for displaying a counter
class CounterSource extends Source {
  final double startValue;
  final double currentValue;
  final String prefix;
  final String suffix;
  final bool countUp;

  CounterSource({
    required super.id,
    required super.name,
    this.startValue = 0,
    this.currentValue = 0,
    this.prefix = '',
    this.suffix = '',
    this.countUp = true,
  }) : super(type: SourceType.counter);

  CounterSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    double? startValue,
    double? currentValue,
    String? prefix,
    String? suffix,
    bool? countUp,
  }) {
    return CounterSource(
      id: id ?? this.id,
      name: name ?? this.name,
      startValue: startValue ?? this.startValue,
      currentValue: currentValue ?? this.currentValue,
      prefix: prefix ?? this.prefix,
      suffix: suffix ?? this.suffix,
      countUp: countUp ?? this.countUp,
    );
  }
}

/// Timer source for displaying elapsed time
class TimerSource extends Source {
  final TimerMode mode;
  final DateTime? startTime;
  final String prefix;
  final String suffix;
  final bool showMilliseconds;

  TimerSource({
    required super.id,
    required super.name,
    this.mode = TimerMode.stopwatch,
    this.startTime,
    this.prefix = '',
    this.suffix = '',
    this.showMilliseconds = true,
  }) : super(type: SourceType.timer);

  TimerSource copyWith({
    String? id,
    String? name,
    SourceType? type,
    bool? isVisible,
    double? volume,
    bool? isMuted,
    TimerMode? mode,
    DateTime? startTime,
    String? prefix,
    String? suffix,
    bool? showMilliseconds,
  }) {
    return TimerSource(
      id: id ?? this.id,
      name: name ?? this.name,
      mode: mode ?? this.mode,
      startTime: startTime ?? this.startTime,
      prefix: prefix ?? this.prefix,
      suffix: suffix ?? this.suffix,
      showMilliseconds: showMilliseconds ?? this.showMilliseconds,
    );
  }
}

enum TimerMode {
  stopwatch,
  countdown,
  currentTime,
}
