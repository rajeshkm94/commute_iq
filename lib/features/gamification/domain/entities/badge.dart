import 'package:equatable/equatable.dart';

/// Badge types for achievements
enum BadgeType {
  firstCommute,
  week1Streak,
  week2Streak,
  month1Streak,
  month3Streak,
  month6Streak,
  year1Streak,
  saver100,
  saver1000,
  saver10000,
  eco10kg,
  eco100kg,
  eco1000kg,
  calculator,
  explorer,
}

/// Achievement badge
class Badge extends Equatable {
  const Badge({
    required this.type,
    required this.name,
    required this.description,
    required this.icon,
    this.unlockedAt,
  });

  final BadgeType type;
  final String name;
  final String description;
  final String icon;
  final DateTime? unlockedAt;

  bool get isUnlocked => unlockedAt != null;

  Badge copyWith({
    BadgeType? type,
    String? name,
    String? description,
    String? icon,
    DateTime? unlockedAt,
  }) {
    return Badge(
      type: type ?? this.type,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      unlockedAt: unlockedAt ?? this.unlockedAt,
    );
  }

  @override
  List<Object?> get props => [type, name, description, icon, unlockedAt];

  /// All available badges
  static List<Badge> get allBadges => [
        const Badge(
          type: BadgeType.firstCommute,
          name: 'First Steps',
          description: 'Log your first commute',
          icon: '🎯',
        ),
        const Badge(
          type: BadgeType.week1Streak,
          name: 'Week Warrior',
          description: 'Log commutes for 7 days straight',
          icon: '🔥',
        ),
        const Badge(
          type: BadgeType.week2Streak,
          name: '2 Week Champion',
          description: 'Log commutes for 14 days straight',
          icon: '⚡',
        ),
        const Badge(
          type: BadgeType.month1Streak,
          name: 'Monthly Master',
          description: 'Log commutes for 30 days straight',
          icon: '🏆',
        ),
        const Badge(
          type: BadgeType.month3Streak,
          name: 'Quarter King',
          description: 'Log commutes for 90 days straight',
          icon: '👑',
        ),
        const Badge(
          type: BadgeType.month6Streak,
          name: 'Half Year Hero',
          description: 'Log commutes for 180 days straight',
          icon: '🌟',
        ),
        const Badge(
          type: BadgeType.year1Streak,
          name: 'Annual Legend',
          description: 'Log commutes for 365 days straight',
          icon: '💎',
        ),
        const Badge(
          type: BadgeType.saver100,
          name: 'Penny Saver',
          description: 'Save ₹100+ with smart choices',
          icon: '💰',
        ),
        const Badge(
          type: BadgeType.saver1000,
          name: 'Budget Boss',
          description: 'Save ₹1,000+ with smart choices',
          icon: '💵',
        ),
        const Badge(
          type: BadgeType.saver10000,
          name: 'Savings Superstar',
          description: 'Save ₹10,000+ with smart choices',
          icon: '🤑',
        ),
        const Badge(
          type: BadgeType.eco10kg,
          name: 'Eco Starter',
          description: 'Reduce 10kg CO2 emissions',
          icon: '🌱',
        ),
        const Badge(
          type: BadgeType.eco100kg,
          name: 'Green Warrior',
          description: 'Reduce 100kg CO2 emissions',
          icon: '🌿',
        ),
        const Badge(
          type: BadgeType.eco1000kg,
          name: 'Planet Protector',
          description: 'Reduce 1,000kg CO2 emissions',
          icon: '🌍',
        ),
        const Badge(
          type: BadgeType.calculator,
          name: 'Number Cruncher',
          description: 'Perform 50+ cost calculations',
          icon: '🧮',
        ),
        const Badge(
          type: BadgeType.explorer,
          name: 'Route Explorer',
          description: 'Add 10+ different routes',
          icon: '🗺️',
        ),
      ];
}
