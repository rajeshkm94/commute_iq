import 'package:commute_iq/features/gamification/domain/entities/badge.dart';
import 'package:commute_iq/features/gamification/services/gamification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late GamificationService gamificationService;
  const List<Badge> unlockedBadges = [];

  setUp(() {
    // unlockedBadges will be reset in gamificationService initialization
    gamificationService = GamificationService(
      onBadgeUnlocked: (badge) {
        unlockedBadges.add(badge);
      },
    );
  });

  group('Badge', () {
    test('should create all badges correctly', () {
      final badges = Badge.allBadges;
      expect(badges.length, 15);
      expect(badges.first.type, BadgeType.firstCommute);
    });

    test('should identify unlocked badges', () {
      const locked = Badge(
        type: BadgeType.firstCommute,
        name: 'Test',
        description: 'Test',
        icon: '🎯',
      );
      expect(locked.isUnlocked, false);

      final unlocked = locked.copyWith(unlockedAt: DateTime.now());
      expect(unlocked.isUnlocked, true);
    });
  });

  group('GamificationService - Streaks', () {
    test('should start streak on first commute', () {
      final date = DateTime(2024);
      gamificationService.logCommute(date);

      expect(gamificationService.currentStreak, 1);
      expect(gamificationService.longestStreak, 1);
      expect(unlockedBadges.length, 1);
      expect(unlockedBadges.first.type, BadgeType.firstCommute);
    });

    test('should increment streak for consecutive days', () {
      gamificationService
        ..logCommute(DateTime(2024))
        ..logCommute(DateTime(2024, 1, 2))
        ..logCommute(DateTime(2024, 1, 3));

      expect(gamificationService.currentStreak, 3);
      expect(gamificationService.longestStreak, 3);
    });

    test('should reset streak after gap', () {
      gamificationService
        ..logCommute(DateTime(2024))
        ..logCommute(DateTime(2024, 1, 2))
        ..logCommute(DateTime(2024, 1, 5)); // 3-day gap

      expect(gamificationService.currentStreak, 1);
      expect(gamificationService.longestStreak, 2);
    });

    test('should unlock week1 badge after 7 days', () {
      for (int i = 0; i < 7; i++) {
        gamificationService.logCommute(DateTime(2024, 1, 1 + i));
      }

      expect(gamificationService.currentStreak, 7);
      expect(
        unlockedBadges.any((b) => b.type == BadgeType.week1Streak),
        true,
      );
    });

    test('should unlock month1 badge after 30 days', () {
      for (int i = 0; i < 30; i++) {
        gamificationService.logCommute(DateTime(2024, 1, 1 + i));
      }

      expect(gamificationService.currentStreak, 30);
      expect(
        unlockedBadges.any((b) => b.type == BadgeType.month1Streak),
        true,
      );
    });

    test('should not duplicate badge unlocks', () {
      // Log 7 days
      for (int i = 0; i < 7; i++) {
        gamificationService.logCommute(DateTime(2024, 1, 1 + i));
      }

      final initialCount =
          unlockedBadges.where((b) => b.type == BadgeType.week1Streak).length;

      // Log more days
      for (int i = 7; i < 14; i++) {
        gamificationService.logCommute(DateTime(2024, 1, 1 + i));
      }

      final finalCount =
          unlockedBadges.where((b) => b.type == BadgeType.week1Streak).length;

      expect(initialCount, 1);
      expect(finalCount, 1); // Should still be 1
    });
  });

  group('GamificationService - Savings', () {
    test('should track total savings', () {
      gamificationService
        ..addSavings(50)
        ..addSavings(75);

      expect(gamificationService.totalSavings, 125);
    });

    test('should unlock saver100 badge', () {
      gamificationService.addSavings(100);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.saver100),
        true,
      );
    });

    test('should unlock saver1000 badge', () {
      gamificationService.addSavings(1000);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.saver1000),
        true,
      );
    });

    test('should unlock saver10000 badge', () {
      gamificationService.addSavings(10000);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.saver10000),
        true,
      );
    });
  });

  group('GamificationService - Eco', () {
    test('should track total CO2 saved', () {
      gamificationService
        ..addCO2Saved(5.5)
        ..addCO2Saved(7.3);

      expect(gamificationService.totalCO2Saved, 12.8);
    });

    test('should unlock eco10kg badge', () {
      gamificationService.addCO2Saved(10);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.eco10kg),
        true,
      );
    });

    test('should unlock eco100kg badge', () {
      gamificationService.addCO2Saved(100);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.eco100kg),
        true,
      );
    });

    test('should unlock eco1000kg badge', () {
      gamificationService.addCO2Saved(1000);

      expect(
        unlockedBadges.any((b) => b.type == BadgeType.eco1000kg),
        true,
      );
    });
  });

  group('GamificationService - Other Achievements', () {
    test('should unlock calculator badge after 50 calculations', () {
      for (int i = 0; i < 50; i++) {
        gamificationService.incrementCalculations();
      }

      expect(gamificationService.totalCalculations, 50);
      expect(
        unlockedBadges.any((b) => b.type == BadgeType.calculator),
        true,
      );
    });

    test('should unlock explorer badge after 10 routes', () {
      gamificationService.setRouteCount(10);

      expect(gamificationService.totalRoutes, 10);
      expect(
        unlockedBadges.any((b) => b.type == BadgeType.explorer),
        true,
      );
    });
  });

  group('GamificationService - Badge Progress', () {
    test('should calculate streak progress correctly', () {
      gamificationService
        ..logCommute(DateTime(2024))
        ..logCommute(DateTime(2024, 1, 2))
        ..logCommute(DateTime(2024, 1, 3));

      final progress =
          gamificationService.getBadgeProgress(BadgeType.week1Streak);
      expect(progress, closeTo(42.857, 0.01)); // 3/7 * 100
    });

    test('should calculate savings progress correctly', () {
      gamificationService.addSavings(250);

      final progress =
          gamificationService.getBadgeProgress(BadgeType.saver1000);
      expect(progress, 25); // 250/1000 * 100
    });

    test('should cap progress at 100%', () {
      gamificationService.addSavings(2000);

      final progress =
          gamificationService.getBadgeProgress(BadgeType.saver1000);
      expect(progress, 100);
    });
  });

  group('GamificationService - Motivational Messages', () {
    test('should return appropriate message for new user', () {
      final message = gamificationService.getMotivationalMessage();
      expect(message.contains('Start'), true);
    });

    test('should return streak message for active users', () {
      for (int i = 0; i < 10; i++) {
        gamificationService.logCommute(DateTime(2024, 1, 1 + i));
      }

      final message = gamificationService.getMotivationalMessage();
      expect(message.contains('streak'), true);
    });

    test('should return savings message when significant', () {
      gamificationService.addSavings(1500);

      final message = gamificationService.getMotivationalMessage();
      expect(message.contains('saved'), true);
    });
  });

  group('GamificationService - Reset', () {
    test('should reset all stats', () {
      gamificationService
        ..logCommute(DateTime(2024))
        ..addSavings(500)
        ..addCO2Saved(25)
        ..incrementCalculations()
        ..reset();

      expect(gamificationService.currentStreak, 0);
      expect(gamificationService.totalSavings, 0);
      expect(gamificationService.totalCO2Saved, 0);
      expect(gamificationService.totalCalculations, 0);
      expect(gamificationService.unlockedBadges.isEmpty, true);
    });
  });

  group('GamificationService - getAllBadges', () {
    test('should return all badges with unlock status', () {
      gamificationService
        ..logCommute(DateTime.now())
        ..addSavings(100);

      final allBadges = gamificationService.getAllBadges();

      expect(allBadges.length, Badge.allBadges.length);
      expect(
        allBadges.where((b) => b.isUnlocked).length,
        greaterThan(0),
      );
    });
  });
}
