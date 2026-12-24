class AstroScoreFactor {
  const AstroScoreFactor({
    required this.id,
    required this.favorableFraction,
    required this.weight,
    required this.isAvailable,
  }) : assert(favorableFraction >= 0 && favorableFraction <= 1),
       assert(weight > 0 && weight <= 1);

  final String id;
  final double favorableFraction;
  final double weight;
  final bool isAvailable;
}

class AstroScoreAssessment {
  const AstroScoreAssessment({
    required this.value,
    required this.coverageFraction,
    required this.methodVersion,
    required this.isPartial,
    required this.canReplaceDemo,
  });

  final int? value;
  final double coverageFraction;
  final String methodVersion;
  final bool isPartial;
  final bool canReplaceDemo;
}

enum AstroScoreTargetType {
  meteorShower,
  lunar,
  planet,
  deepSky,
  aurora,
  eclipse,
}

class AstroScoreProfile {
  const AstroScoreProfile({
    required this.targetType,
    required this.methodVersion,
    required this.factorWeights,
  });

  final AstroScoreTargetType targetType;
  final String methodVersion;
  final Map<String, double> factorWeights;

  static const profiles = <AstroScoreTargetType, AstroScoreProfile>{
    AstroScoreTargetType.meteorShower: AstroScoreProfile(
      targetType: AstroScoreTargetType.meteorShower,
      methodVersion: 'meteor-profile-v0.1-unvalidated',
      factorWeights: {'darkness': 0.35, 'moon': 0.30, 'clouds': 0.35},
    ),
    AstroScoreTargetType.lunar: AstroScoreProfile(
      targetType: AstroScoreTargetType.lunar,
      methodVersion: 'lunar-profile-v0.1-unvalidated',
      factorWeights: {'elevation': 0.40, 'clouds': 0.45, 'wind': 0.15},
    ),
    AstroScoreTargetType.planet: AstroScoreProfile(
      targetType: AstroScoreTargetType.planet,
      methodVersion: 'planet-profile-v0.1-unvalidated',
      factorWeights: {'elevation': 0.40, 'clouds': 0.35, 'seeing': 0.25},
    ),
    AstroScoreTargetType.deepSky: AstroScoreProfile(
      targetType: AstroScoreTargetType.deepSky,
      methodVersion: 'deep-sky-profile-v0.1-unvalidated',
      factorWeights: {
        'darkness': 0.25,
        'moon': 0.20,
        'clouds': 0.25,
        'transparency': 0.20,
        'lightPollution': 0.10,
      },
    ),
    AstroScoreTargetType.aurora: AstroScoreProfile(
      targetType: AstroScoreTargetType.aurora,
      methodVersion: 'aurora-profile-v0.1-unvalidated',
      factorWeights: {
        'auroralOval': 0.40,
        'darkness': 0.25,
        'clouds': 0.25,
        'latitude': 0.10,
      },
    ),
    AstroScoreTargetType.eclipse: AstroScoreProfile(
      targetType: AstroScoreTargetType.eclipse,
      methodVersion: 'eclipse-profile-v0.1-unvalidated',
      factorWeights: {'localCircumstances': 0.65, 'clouds': 0.35},
    ),
  };
}

class AstroScoreV0 {
  const AstroScoreV0();

  static const version = 'astro-score-v0.1-experimental';
  static const minimumDisplayCoverage = 0.70;

  AstroScoreAssessment evaluate(List<AstroScoreFactor> factors) {
    final available = factors.where((factor) => factor.isAvailable).toList();
    final coverage = available.fold<double>(
      0,
      (sum, factor) => sum + factor.weight,
    );
    if (available.isEmpty || coverage == 0) {
      return const AstroScoreAssessment(
        value: null,
        coverageFraction: 0,
        methodVersion: version,
        isPartial: true,
        canReplaceDemo: false,
      );
    }
    final weighted = available.fold<double>(
      0,
      (sum, factor) => sum + factor.favorableFraction * factor.weight,
    );
    final value = (weighted / coverage * 100).round().clamp(0, 100);
    final partial = coverage < 0.999;
    return AstroScoreAssessment(
      value: value,
      coverageFraction: coverage.clamp(0, 1),
      methodVersion: version,
      isPartial: partial,
      canReplaceDemo: coverage >= minimumDisplayCoverage,
    );
  }
}
