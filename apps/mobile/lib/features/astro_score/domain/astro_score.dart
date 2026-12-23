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
