/// One level of the passport (master brief, section 7.4).
class Level {
  const Level({
    required this.number,
    required this.name,
    required this.minXp,
    this.nextXp,
  });

  /// From 1 to 5; also the number of lit stars in the Constelação visual.
  final int number;
  final String name;

  /// Lowest total XP of this level.
  final int minXp;

  /// Lowest total XP of the next level; null at the last level.
  final int? nextXp;

  bool get isLast => nextXp == null;

  /// Progress inside this level, from 0 to 1 (always 1 at the last level).
  double progressFor(int xp) {
    final int? next = nextXp;
    if (next == null) {
      return 1.0;
    }
    final double value = (xp - minXp) / (next - minXp);
    return value < 0.0 ? 0.0 : (value > 1.0 ? 1.0 : value);
  }
}

/// Levels derived from total XP with the thresholds 100, 250, 500 and 1000
/// (business rule BR-24).
abstract final class LevelTable {
  static const List<Level> levels = <Level>[
    Level(number: 1, name: 'Aprendiz de sabores', minXp: 0, nextXp: 100),
    Level(number: 2, name: 'Aventureiro gastronômico', minXp: 100, nextXp: 250),
    Level(number: 3, name: 'Explorador sergipano', minXp: 250, nextXp: 500),
    Level(number: 4, name: 'Mestre dos sabores', minXp: 500, nextXp: 1000),
    Level(number: 5, name: 'Embaixador de Sergipe', minXp: 1000),
  ];

  /// The level reached with [xp] points.
  static Level forXp(int xp) {
    Level reached = levels.first;
    for (final Level level in levels) {
      if (xp >= level.minXp) {
        reached = level;
      }
    }
    return reached;
  }
}
