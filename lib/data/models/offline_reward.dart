class OfflineReward {
  const OfflineReward({required this.duration, required this.coins});

  final Duration duration;
  final double coins;

  OfflineReward plus(OfflineReward next) => OfflineReward(
        duration: duration + next.duration,
        coins: coins + next.coins,
      );

  Map<String, Object> toJson() => {
        'seconds': duration.inSeconds,
        'coins': coins,
      };

  static OfflineReward? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final seconds = json['seconds'];
    final coins = json['coins'];
    if (seconds is! int ||
        seconds <= 0 ||
        coins is! num ||
        !coins.isFinite ||
        coins <= 0) {
      return null;
    }
    return OfflineReward(
        duration: Duration(seconds: seconds), coins: coins.toDouble());
  }
}
