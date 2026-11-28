import 'package:bara_domain/src/journey.dart';
import 'package:meta/meta.dart';

/// One reward the user has earned.
@immutable
class RewardGrant implements Comparable<RewardGrant> {
  /// Creates a grant.
  const RewardGrant({required this.rewardId, required this.source});

  /// The reward (unique per user, like `reward_grants`).
  final String rewardId;

  /// Why it was earned: `journey:<id>/<waypointId>` or
  /// `journey:<id>/complete`.
  final String source;

  @override
  int compareTo(RewardGrant other) {
    final byId = rewardId.compareTo(other.rewardId);
    return byId != 0 ? byId : source.compareTo(other.source);
  }

  @override
  bool operator ==(Object other) =>
      other is RewardGrant &&
      other.rewardId == rewardId &&
      other.source == source;

  @override
  int get hashCode => Object.hash(rewardId, source);

  @override
  String toString() => '$rewardId<-$source';
}

/// Every reward earned from [journeys].
///
/// Streak length never grants a reward: the streak follows the "no points,
/// badges or leaderboard" rule, so it stays a plain count with a cozy day.
///
/// Deterministic and idempotent: the result depends only on the inputs, is
/// sorted by `rewardId`, and holds each `rewardId` once. When two sources
/// grant the same reward, the lexicographically smallest source is kept.
List<RewardGrant> computeRewardGrants({
  required List<JourneyProgress> journeys,
}) {
  final all = <RewardGrant>[
    for (final p in journeys) ...[
      for (final w in p.reached)
        RewardGrant(
          rewardId: w.rewardId,
          source: 'journey:${p.journey.id}/${w.id}',
        ),
      if (p.completed && p.journey.completionRewardId != null)
        RewardGrant(
          rewardId: p.journey.completionRewardId!,
          source: 'journey:${p.journey.id}/complete',
        ),
    ],
  ]..sort();
  final seen = <String>{};
  return List.unmodifiable(all.where((g) => seen.add(g.rewardId)));
}

/// Grants in [computed] whose `rewardId` is not in [alreadyGranted]: what an
/// `INSERT … ON CONFLICT DO NOTHING` would add.
List<RewardGrant> newGrants(
  List<RewardGrant> computed,
  Iterable<String> alreadyGranted,
) {
  final have = alreadyGranted.toSet();
  return List.unmodifiable(computed.where((g) => !have.contains(g.rewardId)));
}
