import 'package:bara_health/bara_health.dart';
import 'package:bara_health/src/messages.g.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers host-API messages on the real channels, so these tests exercise
/// the generated Pigeon codec end to end.
void _mockHost(
  TestDefaultBinaryMessengerBinding binding,
  String method,
  Object? Function(List<Object?> args) reply,
) {
  const codec = BaraHealthEventsApi.pigeonChannelCodec;
  binding.defaultBinaryMessenger.setMockMessageHandler(
    'dev.flutter.pigeon.bara_health.BaraHealthHostApi.$method',
    (message) async {
      final args = (codec.decodeMessage(message) as List<Object?>?) ?? const [];
      return codec.encodeMessage(<Object?>[reply(args)]);
    },
  );
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late BaraHealth health;

  setUp(() => health = BaraHealth());
  tearDown(() => health.dispose());

  test('todayTotals decodes the native reply', () async {
    _mockHost(binding, 'todayTotals', (_) {
      return DayTotals(
        day: '2026-11-26',
        timeZone: 'Asia/Kolkata',
        steps: 6420,
        distanceMeters: 4810.5,
        distanceEstimated: false,
        source: TotalsSource.healthStore,
        suspectedDenied: false,
      );
    });
    final today = await health.todayTotals();
    expect(today.steps, 6420);
    expect(today.timeZone, 'Asia/Kolkata');
    expect(today.source, TotalsSource.healthStore);
  });

  test('dailyTotals sends the day range and validates it first', () async {
    List<Object?>? sent;
    _mockHost(binding, 'dailyTotals', (args) {
      sent = args;
      return <DayTotals>[];
    });
    await health.dailyTotals('2026-10-28', '2026-11-26');
    expect(sent, ['2026-10-28', '2026-11-26']);
    expect(
      () => health.dailyTotals('2026-11-26', '2026-10-28'),
      throwsArgumentError,
    );
    expect(() => health.hourlySteps('26/11/2026'), throwsFormatException);
  });

  test('native errors surface as PlatformException with the code', () async {
    binding.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.bara_health.BaraHealthHostApi.todayTotals',
      (_) async => BaraHealthEventsApi.pigeonChannelCodec.encodeMessage(
        <Object?>[BaraHealthErrorCodes.healthLocked, 'locked', null],
      ),
    );
    await expectLater(
      health.todayTotals(),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          BaraHealthErrorCodes.healthLocked,
        ),
      ),
    );
  });

  test('events from native reach the streams', () async {
    final walks = <LiveWalkSample>[];
    final refreshes = <BackgroundRefreshEvent>[];
    final s1 = health.liveWalkUpdates.listen(walks.add);
    final s2 = health.backgroundRefreshes.listen(refreshes.add);

    const codec = BaraHealthEventsApi.pigeonChannelCodec;
    Future<void> send(String method, Object arg) =>
        binding.defaultBinaryMessenger.handlePlatformMessage(
          'dev.flutter.pigeon.bara_health.BaraHealthEventsApi.$method',
          codec.encodeMessage(<Object?>[arg]),
          (_) {},
        );

    await send(
      'onLiveWalkUpdate',
      LiveWalkSample(
        startedAtEpochMs: 1,
        elapsedMs: 1000,
        steps: 12,
        distanceMeters: 9,
        distanceEstimated: false,
      ),
    );
    await send(
      'onBackgroundRefresh',
      BackgroundRefreshEvent(
        atEpochMs: 2,
        snapshotWritten: false,
        widgetsReloaded: false,
        healthLocked: true,
      ),
    );
    await pumpEventQueue();
    expect(walks.single.steps, 12);
    expect(refreshes.single.healthLocked, isTrue);
    expect(refreshes.single.today, isNull);
    await s1.cancel();
    await s2.cancel();
  });
}
