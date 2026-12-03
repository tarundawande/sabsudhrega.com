import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:sabsudhrega_frontend/features/customer/presentation/hero_video_session.dart';

class _Video extends VideoPlayerController {
  _Video(this.events, {this.ready}) : super.asset('test.mp4');
  final List<String> events;
  final Completer<void>? ready;
  bool closed = false;
  int disposals = 0;
  void record(String event) {
    expect(closed, false, reason: '$event after disposal');
    events.add(event);
  }

  @override
  Future<void> initialize() async {
    record('initialize');
    await ready?.future;
  }

  @override
  Future<void> setLooping(bool value) async {
    record('loop');
  }

  @override
  Future<void> play() async {
    record('play');
  }

  @override
  Future<void> pause() async {
    record('pause');
  }

  @override
  // Test double never initializes a platform player; native disposal is replaced.
  // ignore: must_call_super
  Future<void> dispose() async {
    record('dispose');
    closed = true;
    disposals++;
  }
}

void main() {
  test(
    'latest selection wins while initialization pending; exactly one disposal',
    () async {
      final gate = Completer<void>();
      final events = <String>[];
      final created = <_Video>[];
      final session = HeroVideoSession((i) {
        final v = _Video(events, ready: i == 0 ? gate : null);
        created.add(v);
        return v;
      });
      session.setActive(true);
      session.select(0);
      await Future<void>.delayed(Duration.zero);
      session.select(1);
      session.select(2);
      gate.complete();
      await session.settled;
      expect(session.index, 2);
      expect(created.length, 2);
      expect(created.first.disposals, 1);
      expect(events.where((e) => e == 'play').length, 1);
      session.dispose();
      await session.settled;
      expect(created.every((v) => v.disposals == 1), true);
    },
  );
  test('background during initialization does not autoplay; route/tab return resumes', () async {
    final gate = Completer<void>();
    final events = <String>[];
    final v = _Video(events, ready: gate);
    final session = HeroVideoSession((_) => v);
    session.setActive(true);
    session.select(0);
    await Future<void>.delayed(Duration.zero);
    session.setActive(false);
    gate.complete();
    await session.settled;
    expect(events.contains('play'), false);
    await session.setActive(true);
    expect(events.last, 'play');
    await session.setActive(false);
    expect(events.last, 'pause');
    session.dispose();
    await session.settled;
    expect(v.disposals, 1);
  });
  test('disposal during initialization never publishes or plays obsolete controller', () async {
    final gate = Completer<void>();
    final events = <String>[];
    final v = _Video(events, ready: gate);
    final session = HeroVideoSession((_) => v);
    session.setActive(true);
    session.select(0);
    await Future<void>.delayed(Duration.zero);
    session.dispose();
    gate.complete();
    await session.settled;
    expect(events.contains('play'), false);
    expect(v.disposals, 1);
    expect(session.controller, null);
  });
}
