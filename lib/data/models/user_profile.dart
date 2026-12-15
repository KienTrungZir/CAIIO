enum Gender { male, female }

enum FitnessGoal { lose, maintain, gain }

class UserProfile {
  const UserProfile({
    this.weightKg = 62.0,
    this.heightCm = 168.0,
    this.age = 22,
    this.gender = Gender.male,
    this.activityFactor = 1.375,
    this.goal = FitnessGoal.maintain,
  });

  final double weightKg;
  final double heightCm;
  final int age;
  final Gender gender;
  final double activityFactor;
  final FitnessGoal goal;

  UserProfile copyWith({
    double? weightKg,
    double? heightCm,
    int? age,
    Gender? gender,
    double? activityFactor,
    FitnessGoal? goal,
  }) {
    return UserProfile(
      weightKg: weightKg ?? this.weightKg,
      heightCm: heightCm ?? this.heightCm,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      activityFactor: activityFactor ?? this.activityFactor,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() => {
        'weightKg': weightKg,
        'heightCm': heightCm,
        'age': age,
        'gender': gender.name,
        'activityFactor': activityFactor,
        'goal': goal.name,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 62.0,
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 168.0,
        age: (json['age'] as num?)?.toInt() ?? 22,
        gender: Gender.values.firstWhere(
          (e) => e.name == json['gender'],
          orElse: () => Gender.male,
        ),
        activityFactor: (json['activityFactor'] as num?)?.toDouble() ?? 1.375,
        goal: FitnessGoal.values.firstWhere(
          (e) => e.name == json['goal'],
          orElse: () => FitnessGoal.maintain,
        ),
      );
}
