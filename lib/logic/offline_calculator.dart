import '../data/models/offline_reward.dart';

OfflineReward calculateOffline({
  required DateTime now,
  required DateTime lastSeen,
  required Duration cap,
  required double autoRate,
  required double efficiency,
}) {
  final seconds = now.difference(lastSeen).inSeconds.clamp(0, cap.inSeconds);
  return OfflineReward(
    duration: Duration(seconds: seconds),
    coins: autoRate * seconds * efficiency,
  );
}
