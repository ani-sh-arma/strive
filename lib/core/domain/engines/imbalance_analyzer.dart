import '../anatomy_ids.dart';
import '../entities/analytics_entities.dart';

/// Pure Dart structural imbalance analyzer checking key agonist/antagonist and
/// sub-head ratios across the 28 sub-muscles.
class ImbalanceAnalyzer {
  const ImbalanceAnalyzer();

  /// Evaluates all 6 biomechanical balance ratios and returns actionable alerts
  /// sorted from highest severity to mild.
  List<ImbalanceAlert> analyze(Map<String, SubMuscleStats> stats) {
    double sets(String id) => stats[id]?.effectiveWeeklySets ?? 0.0;

    final alerts = <ImbalanceAlert>[];

    // 1. Quad : Hamstring
    final quads = sets(AnatomyIds.rectusFemoris) +
        sets(AnatomyIds.vastusLateralis) +
        sets(AnatomyIds.vastusMedialis);
    final hams = sets(AnatomyIds.hamstringsOuter) +
        sets(AnatomyIds.hamstringsInner);
    _checkPair(
      alerts: alerts,
      id: 'quad_to_hamstring',
      title: 'Quad-dominant lower body',
      dominantLabel: 'Quads',
      laggingLabel: 'Hamstrings',
      dominantSets: quads,
      laggingSets: hams,
      minDominantThreshold: 4.0,
      ratioThreshold: 1.5,
      highRatioThreshold: 2.3,
      laggingSubMuscleIds: const [
        AnatomyIds.hamstringsOuter,
        AnatomyIds.hamstringsInner,
      ],
      recommendation:
          'Add seated or lying leg curls and a hip hinge (RDL) to protect knees and balance leg development.',
    );

    // 2. Push : Pull
    final push = sets(AnatomyIds.upperChest) +
        sets(AnatomyIds.midChest) +
        sets(AnatomyIds.lowerChest) +
        sets(AnatomyIds.frontDelt) +
        sets(AnatomyIds.tricepsLong) +
        sets(AnatomyIds.tricepsLatMed);
    final pull = sets(AnatomyIds.lats) +
        sets(AnatomyIds.midBack) +
        sets(AnatomyIds.upperTraps) +
        sets(AnatomyIds.rearDelt) +
        sets(AnatomyIds.bicepsLong) +
        sets(AnatomyIds.bicepsShort) +
        sets(AnatomyIds.brachialis);
    _checkPair(
      alerts: alerts,
      id: 'push_to_pull',
      title: 'Push-heavy balance',
      dominantLabel: 'Push',
      laggingLabel: 'Pull',
      dominantSets: push,
      laggingSets: pull,
      minDominantThreshold: 8.0,
      ratioThreshold: 1.35,
      highRatioThreshold: 1.85,
      laggingSubMuscleIds: const [
        AnatomyIds.midBack,
        AnatomyIds.rearDelt,
        AnatomyIds.lats,
      ],
      recommendation:
          'Balance pressing volume with extra rows, face pulls, or pull-ups to keep shoulders healthy.',
    );

    // 3. Front + Side Delt : Rear Delt
    final frontSideDelt =
        sets(AnatomyIds.frontDelt) + sets(AnatomyIds.sideDelt);
    final rearDelt = sets(AnatomyIds.rearDelt);
    _checkPair(
      alerts: alerts,
      id: 'delt_front_to_rear',
      title: 'Rear delts lagging behind',
      dominantLabel: 'Front & Side Delts',
      laggingLabel: 'Rear Delts',
      dominantSets: frontSideDelt,
      laggingSets: rearDelt,
      minDominantThreshold: 5.0,
      ratioThreshold: 2.5,
      highRatioThreshold: 4.0,
      laggingSubMuscleIds: const [AnatomyIds.rearDelt],
      recommendation:
          'Schedule reverse pec deck, rear delt cable flyes, or chest-supported face pulls 2x weekly.',
    );

    // 4. Mid + Lower Chest : Upper Chest
    final midLowerChest =
        sets(AnatomyIds.midChest) + sets(AnatomyIds.lowerChest);
    final upperChest = sets(AnatomyIds.upperChest);
    _checkPair(
      alerts: alerts,
      id: 'chest_lower_to_upper',
      title: 'Upper chest under-dosed',
      dominantLabel: 'Mid & Lower Chest',
      laggingLabel: 'Upper Chest',
      dominantSets: midLowerChest,
      laggingSets: upperChest,
      minDominantThreshold: 4.0,
      ratioThreshold: 2.5,
      highRatioThreshold: 4.0,
      laggingSubMuscleIds: const [AnatomyIds.upperChest],
      recommendation:
          'Prioritize 15–30° incline dumbbell presses or low-to-high cable flyes early in push sessions.',
    );

    // 5. Vertical Pull (Lats) : Horizontal Pull (Mid Back)
    final lats = sets(AnatomyIds.lats);
    final midBack = sets(AnatomyIds.midBack);
    _checkPair(
      alerts: alerts,
      id: 'pull_vertical_to_horizontal',
      title: 'Mid back trailing lats',
      dominantLabel: 'Lats',
      laggingLabel: 'Mid Back',
      dominantSets: lats,
      laggingSets: midBack,
      minDominantThreshold: 4.0,
      ratioThreshold: 2.0,
      highRatioThreshold: 3.2,
      laggingSubMuscleIds: const [AnatomyIds.midBack],
      recommendation:
          'Add chest-supported wide-grip rows or scapular-retraction cable rows for upper/mid-back thickness.',
    );

    // 6. Gastrocnemius : Soleus
    final gastroc = sets(AnatomyIds.gastrocnemius);
    final soleus = sets(AnatomyIds.soleus);
    _checkPair(
      alerts: alerts,
      id: 'calf_gastroc_to_soleus',
      title: 'Soleus missing from calf work',
      dominantLabel: 'Gastrocnemius',
      laggingLabel: 'Soleus',
      dominantSets: gastroc,
      laggingSets: soleus,
      minDominantThreshold: 3.0,
      ratioThreshold: 2.5,
      highRatioThreshold: 4.0,
      laggingSubMuscleIds: const [AnatomyIds.soleus],
      recommendation:
          'Pair straight-leg calf raises with seated (bent-knee) calf raises to fully target the soleus.',
    );

    alerts.sort((a, b) => b.severity.index.compareTo(a.severity.index));
    return alerts;
  }

  void _checkPair({
    required List<ImbalanceAlert> alerts,
    required String id,
    required String title,
    required String dominantLabel,
    required String laggingLabel,
    required double dominantSets,
    required double laggingSets,
    required double minDominantThreshold,
    required double ratioThreshold,
    required double highRatioThreshold,
    required List<String> laggingSubMuscleIds,
    required String recommendation,
  }) {
    if (dominantSets < minDominantThreshold) return;

    final ratio = laggingSets <= 0.001
        ? double.infinity
        : dominantSets / laggingSets;

    if (ratio < ratioThreshold) return;

    final ImbalanceSeverity severity;
    if (laggingSets <= 0.001 || ratio >= highRatioThreshold) {
      severity = ImbalanceSeverity.high;
    } else if (ratio >= (ratioThreshold + highRatioThreshold) / 2) {
      severity = ImbalanceSeverity.moderate;
    } else {
      severity = ImbalanceSeverity.mild;
    }

    final ratioLabel =
        ratio.isInfinite ? '∞ : 1' : '${ratio.toStringAsFixed(1)} : 1';
    final domStr = _fmt(dominantSets);
    final lagStr = _fmt(laggingSets);

    alerts.add(
      ImbalanceAlert(
        id: id,
        title: title,
        description:
            '$dominantLabel ($domStr sets) outpaces $laggingLabel ($lagStr sets) at $ratioLabel.',
        recommendation: recommendation,
        severity: severity,
        dominantLabel: dominantLabel,
        laggingLabel: laggingLabel,
        dominantSets: _round1(dominantSets),
        laggingSets: _round1(laggingSets),
        ratio: ratio,
        laggingSubMuscleIds: laggingSubMuscleIds,
      ),
    );
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;

  static String _fmt(double v) {
    final rounded = _round1(v);
    return rounded % 1 == 0
        ? rounded.toInt().toString()
        : rounded.toStringAsFixed(1);
  }
}
