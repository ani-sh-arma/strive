/// Canonical IDs for all 11 Muscle Groups and 28 Sub-Muscles in MyoForge.
///
/// These string constants form the single source of truth shared across:
/// - Pure Dart domain entities & calculation engines
/// - Persistence seed data (Drift/SQLite or any future storage backend)
/// - 3D WebGL anatomical mesh node IDs (`assets/body3d/body_viewer.html`)
/// - 2D fallback SVG/canvas anatomical hit targets
abstract final class AnatomyIds {
  // ---------------------------------------------------------------------------
  // 11 Major Muscle Group IDs
  // ---------------------------------------------------------------------------
  static const String shoulders = 'shoulders';
  static const String chest = 'chest';
  static const String back = 'back';
  static const String biceps = 'biceps';
  static const String triceps = 'triceps';
  static const String forearms = 'forearms';
  static const String abs = 'abs';
  static const String glutes = 'glutes';
  static const String quads = 'quads';
  static const String hamstrings = 'hamstrings';
  static const String calves = 'calves';

  static const List<String> allGroups = [
    shoulders,
    chest,
    back,
    biceps,
    triceps,
    forearms,
    abs,
    glutes,
    quads,
    hamstrings,
    calves,
  ];

  // ---------------------------------------------------------------------------
  // 28 Sub-Muscle IDs
  // ---------------------------------------------------------------------------
  // Shoulders (3)
  static const String frontDelt = 'front_delt';
  static const String sideDelt = 'side_delt';
  static const String rearDelt = 'rear_delt';

  // Chest (3)
  static const String upperChest = 'upper_chest';
  static const String midChest = 'mid_chest';
  static const String lowerChest = 'lower_chest';

  // Back (4)
  static const String lats = 'lats';
  static const String upperTraps = 'upper_traps';
  static const String midBack = 'mid_back';
  static const String lowerBack = 'lower_back';

  // Biceps (3)
  static const String bicepsLong = 'biceps_long';
  static const String bicepsShort = 'biceps_short';
  static const String brachialis = 'brachialis';

  // Triceps (2)
  static const String tricepsLong = 'triceps_long';
  static const String tricepsLatMed = 'triceps_lat_med';

  // Forearms (2)
  static const String forearmFlexors = 'forearm_flexors';
  static const String forearmExtensors = 'forearm_extensors';

  // Abs (2)
  static const String rectusAbdominis = 'rectus_abdominis';
  static const String obliques = 'obliques';

  // Glutes (2)
  static const String gluteMax = 'glute_max';
  static const String gluteMed = 'glute_med';

  // Quads (3)
  static const String rectusFemoris = 'rectus_femoris';
  static const String vastusLateralis = 'vastus_lateralis';
  static const String vastusMedialis = 'vastus_medialis';

  // Hamstrings (2)
  static const String hamstringsOuter = 'hamstrings_outer';
  static const String hamstringsInner = 'hamstrings_inner';

  // Calves (2)
  static const String gastrocnemius = 'gastrocnemius';
  static const String soleus = 'soleus';

  static const List<String> allSubMuscles = [
    frontDelt,
    sideDelt,
    rearDelt,
    upperChest,
    midChest,
    lowerChest,
    lats,
    upperTraps,
    midBack,
    lowerBack,
    bicepsLong,
    bicepsShort,
    brachialis,
    tricepsLong,
    tricepsLatMed,
    forearmFlexors,
    forearmExtensors,
    rectusAbdominis,
    obliques,
    gluteMax,
    gluteMed,
    rectusFemoris,
    vastusLateralis,
    vastusMedialis,
    hamstringsOuter,
    hamstringsInner,
    gastrocnemius,
    soleus,
  ];

  /// Maps each muscle group ID to its ordered list of child sub-muscle IDs.
  static const Map<String, List<String>> groupToSubMuscles = {
    shoulders: [frontDelt, sideDelt, rearDelt],
    chest: [upperChest, midChest, lowerChest],
    back: [lats, upperTraps, midBack, lowerBack],
    biceps: [bicepsLong, bicepsShort, brachialis],
    triceps: [tricepsLong, tricepsLatMed],
    forearms: [forearmFlexors, forearmExtensors],
    abs: [rectusAbdominis, obliques],
    glutes: [gluteMax, gluteMed],
    quads: [rectusFemoris, vastusLateralis, vastusMedialis],
    hamstrings: [hamstringsOuter, hamstringsInner],
    calves: [gastrocnemius, soleus],
  };

  /// Reverse lookup: sub-muscle ID → parent muscle group ID.
  static const Map<String, String> subMuscleToGroup = {
    frontDelt: shoulders,
    sideDelt: shoulders,
    rearDelt: shoulders,
    upperChest: chest,
    midChest: chest,
    lowerChest: chest,
    lats: back,
    upperTraps: back,
    midBack: back,
    lowerBack: back,
    bicepsLong: biceps,
    bicepsShort: biceps,
    brachialis: biceps,
    tricepsLong: triceps,
    tricepsLatMed: triceps,
    forearmFlexors: forearms,
    forearmExtensors: forearms,
    rectusAbdominis: abs,
    obliques: abs,
    gluteMax: glutes,
    gluteMed: glutes,
    rectusFemoris: quads,
    vastusLateralis: quads,
    vastusMedialis: quads,
    hamstringsOuter: hamstrings,
    hamstringsInner: hamstrings,
    gastrocnemius: calves,
    soleus: calves,
  };

  /// Human-readable display names for the 11 major muscle groups.
  static const Map<String, String> groupDisplayNames = {
    shoulders: 'Shoulders',
    chest: 'Chest',
    back: 'Back',
    biceps: 'Biceps',
    triceps: 'Triceps',
    forearms: 'Forearms',
    abs: 'Abs',
    glutes: 'Glutes',
    quads: 'Quads',
    hamstrings: 'Hamstrings',
    calves: 'Calves',
  };

  /// Human-readable display names for all 28 sub-muscles.
  static const Map<String, String> subMuscleDisplayNames = {
    frontDelt: 'Front Delt',
    sideDelt: 'Side Delt',
    rearDelt: 'Rear Delt',
    upperChest: 'Upper Chest',
    midChest: 'Mid Chest',
    lowerChest: 'Lower Chest',
    lats: 'Lats',
    upperTraps: 'Upper Traps',
    midBack: 'Mid Back',
    lowerBack: 'Lower Back',
    bicepsLong: 'Biceps (Long Head)',
    bicepsShort: 'Biceps (Short Head)',
    brachialis: 'Brachialis',
    tricepsLong: 'Triceps (Long Head)',
    tricepsLatMed: 'Triceps (Lateral/Medial)',
    forearmFlexors: 'Forearm Flexors',
    forearmExtensors: 'Forearm Extensors',
    rectusAbdominis: 'Rectus Abdominis',
    obliques: 'Obliques',
    gluteMax: 'Glute Max',
    gluteMed: 'Glute Medius',
    rectusFemoris: 'Rectus Femoris',
    vastusLateralis: 'Vastus Lateralis',
    vastusMedialis: 'Vastus Medialis',
    hamstringsOuter: 'Hamstrings (Outer)',
    hamstringsInner: 'Hamstrings (Inner)',
    gastrocnemius: 'Gastrocnemius',
    soleus: 'Soleus',
  };
}
