// Shapes behind the lobby promo popups.

/// One task inside a Daily Missions section.
class MissionTask {
  const MissionTask({
    required this.key,
    required this.label,
    required this.progress,
    required this.target,
    required this.claimable,
    required this.claimed,
    this.rewardSc,
    this.rewardGc,
  });

  final String key;
  final String label;
  final int progress;
  final int target;
  final bool claimable;
  final bool claimed;
  final num? rewardSc;
  final num? rewardGc;

  /// 0..1 for the progress bar; a zero target means "not a counted task".
  double get fraction =>
      target <= 0 ? 0 : (progress / target).clamp(0, 1).toDouble();

  factory MissionTask.fromJson(Map<String, dynamic> json) => MissionTask(
        key: json['taskKey']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        progress: _int(json['progress']),
        target: _int(json['target']),
        claimable: json['claimable'] == true,
        claimed: json['claimed'] == true,
        rewardSc: json['rewardSc'] == null ? null : _num(json['rewardSc']),
        rewardGc: json['rewardGc'] == null ? null : _num(json['rewardGc']),
      );
}

class MissionSection {
  const MissionSection({
    required this.key,
    required this.title,
    required this.tasks,
  });

  final String key;
  final String title;
  final List<MissionTask> tasks;

  factory MissionSection.fromJson(Map<String, dynamic> json) => MissionSection(
        key: json['key']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        tasks: json['tasks'] is List
            ? (json['tasks'] as List)
                .whereType<Map<String, dynamic>>()
                .map(MissionTask.fromJson)
                .toList()
            : const [],
      );
}

/// GET /daily-mission/status
class DailyMissions {
  const DailyMissions({
    required this.enabled,
    required this.maxRewardSc,
    required this.maxRewardGc,
    required this.checkInEligible,
    required this.checkInDaysRemaining,
    required this.disclaimer,
    required this.sections,
  });

  final bool enabled;
  final num maxRewardSc;
  final num maxRewardGc;
  final bool checkInEligible;
  final int checkInDaysRemaining;
  final String disclaimer;
  final List<MissionSection> sections;

  static const DailyMissions empty = DailyMissions(
    enabled: false,
    maxRewardSc: 0,
    maxRewardGc: 0,
    checkInEligible: false,
    checkInDaysRemaining: 0,
    disclaimer: '',
    sections: [],
  );

  Iterable<MissionTask> get allTasks => sections.expand((s) => s.tasks);
  int get claimableCount => allTasks.where((t) => t.claimable).length;

  factory DailyMissions.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : const {};
    return DailyMissions(
      enabled: map['enabled'] == true,
      maxRewardSc: _num(map['maxRewardScPerDay']),
      maxRewardGc: _num(map['maxRewardGcPerDay']),
      checkInEligible: map['checkInEligible'] == true,
      checkInDaysRemaining: _int(map['checkInDaysRemaining']),
      disclaimer: map['disclaimer']?.toString() ?? '',
      sections: map['sections'] is List
          ? (map['sections'] as List)
              .whereType<Map<String, dynamic>>()
              .map(MissionSection.fromJson)
              .toList()
          : const [],
    );
  }
}

/// GET /referral/profile — the Invite Friend popup.
class ReferralProfile {
  const ReferralProfile({
    required this.code,
    required this.link,
    required this.invited,
    required this.qualified,
  });

  final String code;
  final String link;
  final int invited;
  final int qualified;

  static const ReferralProfile empty =
      ReferralProfile(code: '', link: '', invited: 0, qualified: 0);

  factory ReferralProfile.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : const {};
    return ReferralProfile(
      code: map['referral_code']?.toString() ?? '',
      link: map['referral_link']?.toString() ?? '',
      invited: _int(map['friend_invited_count']),
      qualified: _int(map['friend_qualified_count']),
    );
  }
}

num _num(Object? raw) =>
    raw is num ? raw : num.tryParse(raw?.toString() ?? '') ?? 0;

int _int(Object? raw) => _num(raw).toInt();
