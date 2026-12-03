import 'package:flutter/foundation.dart';
import 'package:video_player/video_player.dart';

/// Single-player ownership. All native operations are serialized, including
/// disposal, so a slow initialization cannot start an obsolete/disposed player.
class HeroVideoSession extends ChangeNotifier {
  HeroVideoSession(this.create);
  final VideoPlayerController Function(int index) create;
  VideoPlayerController? controller;
  int index = -1, _generation = 0;
  bool _active = false, _closed = false;
  Future<void> _queue = Future.value();
  Future<void> get settled => _queue;
  Future<void> _enqueue(Future<void> Function() task) {
    _queue = _queue.then((_) => task()).catchError((Object error) {
      // A native playback failure leaves the existing image fallback usable.
      debugPrint('Customer hero video unavailable: ${error.runtimeType}');
    });
    return _queue;
  }

  Future<void> select(int nextIndex) {
    final generation = ++_generation;
    return _enqueue(() async {
      if (_closed || generation != _generation) return;
      final old = controller;
      controller = null;
      index = -1;
      notifyListeners();
      if (old != null) {
        await old.pause();
        await old.dispose();
      }
      if (_closed || generation != _generation) return;
      final next = create(nextIndex);
      try {
        await next.initialize();
        if (_closed || generation != _generation) {
          await next.dispose();
          return;
        }
        await next.setLooping(true);
        if (_closed || generation != _generation) {
          await next.dispose();
          return;
        }
        controller = next;
        index = nextIndex;
        notifyListeners();
        if (_active) {
          await next.play();
        }
      } catch (_) {
        if (identical(controller, next)) {
          controller = null;
          index = -1;
        }
        await next.dispose();
        if (!_closed) notifyListeners();
      }
    });
  }

  Future<void> setActive(bool active) {
    if (_closed || active == _active) return _queue;
    _active = active;
    return _enqueue(() async {
      final video = controller;
      if (_closed || video == null) return;
      if (_active) {
        await video.play();
      } else {
        await video.pause();
      }
    });
  }

  @override
  void dispose() {
    if (_closed) return;
    _closed = true;
    _generation++;
    _enqueue(() async {
      final old = controller;
      controller = null;
      if (old != null) {
        await old.pause();
        await old.dispose();
      }
    });
    super.dispose();
  }
}
