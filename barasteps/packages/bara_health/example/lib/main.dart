import 'dart:async';

import 'package:bara_health/bara_health.dart';
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

/// Bare-bones harness for checking bara_health on a real device.
class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final StepSource _health = BaraHealth();
  final List<String> _log = [];
  StreamSubscription<LiveWalkSample>? _walkSub;
  bool _walking = false;

  void _add(String line) => setState(() => _log.insert(0, line));

  Future<void> _run(String label, Future<Object?> Function() action) async {
    try {
      final result = await action();
      _add('$label → ${_describe(result)}');
    } on Exception catch (e) {
      _add('$label failed: $e');
    }
  }

  String _describe(Object? value) => switch (value) {
    AvailabilityResult r =>
      '${r.status.name}, background ${r.backgroundReadSupported}, '
          'pedometer ${r.pedometerAvailable}',
    AuthorizationResult r =>
      'steps ${r.steps.name}, distance ${r.distance.name}, '
          'background ${r.backgroundRead.name}, '
          'motion ${r.activityRecognition.name}',
    DayTotals t =>
      '${t.day} ${t.steps} steps, ${t.distanceMeters.toStringAsFixed(0)} m '
          '(${t.source.name}${t.suspectedDenied ? ', suspected denied' : ''})',
    List<DayTotals> days =>
      '${days.length} days, ${days.fold<int>(0, (a, d) => a + d.steps)} steps',
    List<HourBucket> hours => '${hours.length} hourly buckets',
    _ => '$value',
  };

  Future<void> _toggleWalk() async {
    if (_walking) {
      await _run('stop walk', _health.stopLiveWalk);
      await _walkSub?.cancel();
    } else {
      _walkSub = _health.liveWalkUpdates.listen(
        (s) => _add('walk: ${s.steps} steps in ${s.elapsedMs ~/ 1000}s'),
      );
      await _run(
        'start walk',
        () => _health.startLiveWalk(
          LiveWalkOptions(
            strideMeters: 0.75,
            notificationTitle: 'Walking with Bara',
            notificationText: 'Tap to return to BaraSteps',
          ),
        ),
      );
    }
    setState(() => _walking = !_walking);
  }

  @override
  void dispose() {
    unawaited(_walkSub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = BaraDay.format(DateTime.now());
    final buttons = <String, Future<Object?> Function()>{
      'Availability': _health.availability,
      'Request access': _health.requestAuthorization,
      'Today': _health.todayTotals,
      'Last 30 days': () =>
          _health.dailyTotals(BaraDay.add(today, -29), today),
      'Hourly today': () => _health.hourlySteps(today),
      'Background updates': () => _health.enableBackgroundUpdates(
        BackgroundConfig(strideMeters: 0.75, reloadStepDelta: 50),
      ),
      'Install Health Connect': _health.openInstallOrUpdate,
    };
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('bara_health')),
        body: Column(
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (final entry in buttons.entries)
                  OutlinedButton(
                    onPressed: () => _run(entry.key, entry.value),
                    child: Text(entry.key),
                  ),
                FilledButton(
                  onPressed: _toggleWalk,
                  child: Text(_walking ? 'Stop walk' : 'Start walk'),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [for (final line in _log) Text(line)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
