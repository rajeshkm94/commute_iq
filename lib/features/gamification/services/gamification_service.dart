import '../../gamification/domain/entities/badge.dart';

/// Gamification service for tracking achievements and stats
class GamificationService {
  GamificationService({
    required this.onBadgeUnlocked,
  });

  final void Function(Badge) onBadgeUnlocked;

  // Stats
  int _currentStreak = 0;
  int _longestStreak = 0;
  double _totalSavings = 0;
  double _totalCO2Saved = 0;
  int _totalCalculations = 0;
  int _totalRoutes = 0;
  DateTime? _lastCommuteDate;
  final List<Badge> _unlockedBadges = [];

  // Getters
  int get currentStreak => _currentStreak;
  int get longestStreak => _longestStreak;
  double get totalSavings => _totalSavings;
  double get totalCO2Saved => _totalCO2Saved;
  int get totalCalculations => _totalCalculations;
  int get totalRoutes => _totalRoutes;
  List<Badge> get unlockedBadges => List.unmodifiable(_unlockedBadges);

  /// Get all badges with unlock status
  List<Badge> getAllBadges() {
    return Badge.allBadges.map((badge) {
      final unlocked = _unlockedBadges.firstWhere(
        (b) => b.type == badge.type,
        orElse: () => badge,
      );
      return unlocked.isUnlocked ? unlocked : badge;
    }).toList();
  }

  /// Log a commute and update streak
  void logCommute(DateTime date) {
    if (_lastCommuteDate == null) {
      // First commute
      _currentStreak = 1;
      _lastCommuteDate = date;
      _checkAndUnlockBadge(BadgeType.firstCommute);
    } else {
      final daysSinceLastCommute = date.difference(_lastCommuteDate!).inDays;

      if (daysSinceLastCommute == 1) {
        // Consecutive day
        _currentStreak++;
        _lastCommuteDate = date;
      } else if (daysSinceLastCommute > 1) {
        // Streak broken
        _currentStreak = 1;
        _lastCommuteDate = date;
      }
      // Same day = no change
    }

    // Update longest streak
    if (_currentStreak > _longestStreak) {
      _longestStreak = _currentStreak;
    }

    // Check streak badges
    _checkStreakBadges();
  }

  /// Add savings
  void addSavings(double amount) {
    _totalSavings += amount;
    _checkSavingsBadges();
  }

  /// Add CO2 saved
  void addCO2Saved(double kgCO2) {
    _totalCO2Saved += kgCO2;
    _checkEcoBadges();
  }

  /// Increment calculation count
  void incrementCalculations() {
    _totalCalculations++;
    if (_totalCalculations >= 50) {
      _checkAndUnlockBadge(BadgeType.calculator);
    }
  }

  /// Set route count
  void setRouteCount(int count) {
    _totalRoutes = count;
    if (_totalRoutes >= 10) {
      _checkAndUnlockBadge(BadgeType.explorer);
    }
  }

  /// Check and unlock streak badges
  void _checkStreakBadges() {
    if (_currentStreak >= 7) {
      _checkAndUnlockBadge(BadgeType.week1Streak);
    }
    if (_currentStreak >= 14) {
      _checkAndUnlockBadge(BadgeType.week2Streak);
    }
    if (_currentStreak >= 30) {
      _checkAndUnlockBadge(BadgeType.month1Streak);
    }
    if (_currentStreak >= 90) {
      _checkAndUnlockBadge(BadgeType.month3Streak);
    }
    if (_currentStreak >= 180) {
      _checkAndUnlockBadge(BadgeType.month6Streak);
    }
    if (_currentStreak >= 365) {
      _checkAndUnlockBadge(BadgeType.year1Streak);
    }
  }

  /// Check and unlock savings badges
  void _checkSavingsBadges() {
    if (_totalSavings >= 100) {
      _checkAndUnlockBadge(BadgeType.saver100);
    }
    if (_totalSavings >= 1000) {
      _checkAndUnlockBadge(BadgeType.saver1000);
    }
    if (_totalSavings >= 10000) {
      _checkAndUnlockBadge(BadgeType.saver10000);
    }
  }

  /// Check and unlock eco badges
  void _checkEcoBadges() {
    if (_totalCO2Saved >= 10) {
      _checkAndUnlockBadge(BadgeType.eco10kg);
    }
    if (_totalCO2Saved >= 100) {
      _checkAndUnlockBadge(BadgeType.eco100kg);
    }
    if (_totalCO2Saved >= 1000) {
      _checkAndUnlockBadge(BadgeType.eco1000kg);
    }
  }

  /// Check and unlock a specific badge
  void _checkAndUnlockBadge(BadgeType type) {
    // Check if already unlocked
    if (_unlockedBadges.any((b) => b.type == type)) return;

    // Find badge and unlock it
    final badge = Badge.allBadges.firstWhere((b) => b.type == type);
    final unlockedBadge = badge.copyWith(unlockedAt: DateTime.now());
    _unlockedBadges.add(unlockedBadge);

    // Notify callback
    onBadgeUnlocked(unlockedBadge);
  }

  /// Get progress percentage for a specific badge (0-100)
  double getBadgeProgress(BadgeType type) {
    switch (type) {
      case BadgeType.firstCommute:
        return _totalCalculations > 0 ? 100 : 0;
      case BadgeType.week1Streak:
        return (_currentStreak / 7 * 100).clamp(0, 100);
      case BadgeType.week2Streak:
        return (_currentStreak / 14 * 100).clamp(0, 100);
      case BadgeType.month1Streak:
        return (_currentStreak / 30 * 100).clamp(0, 100);
      case BadgeType.month3Streak:
        return (_currentStreak / 90 * 100).clamp(0, 100);
      case BadgeType.month6Streak:
        return (_currentStreak / 180 * 100).clamp(0, 100);
      case BadgeType.year1Streak:
        return (_currentStreak / 365 * 100).clamp(0, 100);
      case BadgeType.saver100:
        return (_totalSavings / 100 * 100).clamp(0, 100);
      case BadgeType.saver1000:
        return (_totalSavings / 1000 * 100).clamp(0, 100);
      case BadgeType.saver10000:
        return (_totalSavings / 10000 * 100).clamp(0, 100);
      case BadgeType.eco10kg:
        return (_totalCO2Saved / 10 * 100).clamp(0, 100);
      case BadgeType.eco100kg:
        return (_totalCO2Saved / 100 * 100).clamp(0, 100);
      case BadgeType.eco1000kg:
        return (_totalCO2Saved / 1000 * 100).clamp(0, 100);
      case BadgeType.calculator:
        return (_totalCalculations / 50 * 100).clamp(0, 100);
      case BadgeType.explorer:
        return (_totalRoutes / 10 * 100).clamp(0, 100);
    }
  }

  /// Get motivational message based on stats
  String getMotivationalMessage() {
    if (_currentStreak >= 30) {
      return r"🔥 Amazing! You're on a $_currentStreak-day streak!"
          .replaceAll(r'$_currentStreak', _currentStreak.toString());
    } else if (_currentStreak >= 7) {
      return r'💪 Great job! Keep that $_currentStreak-day streak going!'
          .replaceAll(r'$_currentStreak', _currentStreak.toString());
    } else if (_totalSavings >= 1000) {
      return '💰 You have saved ₹${_totalSavings.toStringAsFixed(0)}! Smart commuting pays off!';
    } else if (_totalCO2Saved >= 10) {
      return '🌍 You have reduced ${_totalCO2Saved.toStringAsFixed(1)}kg of CO2! Keep it up!';
    } else {
      return '🎯 Start your commute tracking journey today!';
    }
  }

  /// Reset stats (for testing)
  void reset() {
    _currentStreak = 0;
    _longestStreak = 0;
    _totalSavings = 0;
    _totalCO2Saved = 0;
    _totalCalculations = 0;
    _totalRoutes = 0;
    _lastCommuteDate = null;
    _unlockedBadges.clear();
  }
}
