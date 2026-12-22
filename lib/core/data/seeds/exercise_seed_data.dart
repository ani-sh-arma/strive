import '../../domain/anatomy_ids.dart';
import '../../domain/entities/anatomy_entities.dart';

/// Helper builders keeping exercise definitions compact, readable, and strictly typed.
ExerciseMuscleWeight _p(String id, [double weight = 1.0]) =>
    ExerciseMuscleWeight(
      subMuscleId: id,
      weightFactor: weight,
      role: MuscleRole.primary,
    );

ExerciseMuscleWeight _s(String id, [double weight = 0.5]) =>
    ExerciseMuscleWeight(
      subMuscleId: id,
      weightFactor: weight,
      role: MuscleRole.secondary,
    );

/// Curated catalog of 128 biomechanically weighted exercises covering every
/// single one of the 28 canonical sub-muscles with at least 4 primary options.
abstract final class ExerciseSeedData {
  static final List<Exercise> exercises = [
    // =========================================================================
    // SHOULDERS — Front Delt (5)
    // =========================================================================
    Exercise(
      id: 'ex_barbell_overhead_press',
      name: 'Barbell Overhead Press',
      movementPattern: MovementPattern.verticalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.frontDelt),
        _s(AnatomyIds.sideDelt),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.upperChest),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Brace glutes and abs, stack wrists over elbows, press straight overhead and push your head gently through at lockout.',
    ),
    Exercise(
      id: 'ex_seated_db_shoulder_press',
      name: 'Seated Dumbbell Shoulder Press',
      movementPattern: MovementPattern.verticalPush,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.frontDelt),
        _s(AnatomyIds.sideDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Set bench to ~75–80°, tuck elbows slightly forward in the scapular plane, lower to ear level and press smoothly without clanking.',
    ),
    Exercise(
      id: 'ex_arnold_press',
      name: 'Arnold Press',
      movementPattern: MovementPattern.verticalPush,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.frontDelt),
        _s(AnatomyIds.sideDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Start with palms facing you at chin height, smoothly rotate outward as you press overhead, and reverse slowly on the descent.',
    ),
    Exercise(
      id: 'ex_cable_front_raise',
      name: 'Cable Front Raise',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.frontDelt),
        _s(AnatomyIds.upperChest),
      ],
      instructions:
          'Stand slightly ahead of a low pulley, keep torso still, raise arm forward to shoulder height with soft elbow bend, lower under control.',
    ),
    Exercise(
      id: 'ex_landmine_press',
      name: 'Landmine Press',
      movementPattern: MovementPattern.verticalPush,
      equipment: EquipmentType.barbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.frontDelt),
        _s(AnatomyIds.upperChest),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.obliques),
      ],
      instructions:
          'Anchor the barbell at the floor, drive up and slightly inward along the natural arc while keeping ribs down and hips square.',
    ),

    // =========================================================================
    // SHOULDERS — Side Delt (5)
    // =========================================================================
    Exercise(
      id: 'ex_db_lateral_raise',
      name: 'Dumbbell Lateral Raise',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.sideDelt),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Sweep dumbbells slightly forward in the scapular plane to shoulder height, lead with elbows, pause briefly, and lower for 2 seconds.',
    ),
    Exercise(
      id: 'ex_cable_lateral_raise',
      name: 'Cable Lateral Raise',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.sideDelt),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Set pulley at wrist height, step out for constant tension at the bottom stretch, and sweep smoothly to shoulder height.',
    ),
    Exercise(
      id: 'ex_machine_lateral_raise',
      name: 'Machine Lateral Raise',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.sideDelt),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Align shoulders with the machine pivot, drive outward through the elbow pads without shrugging, and control the eccentric.',
    ),
    Exercise(
      id: 'ex_upright_row',
      name: 'EZ-Bar Upright Row',
      movementPattern: MovementPattern.verticalPull,
      equipment: EquipmentType.ezBar,
      muscleWeights: [
        _p(AnatomyIds.sideDelt),
        _s(AnatomyIds.upperTraps),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.bicepsShort),
      ],
      instructions:
          'Use a shoulder-width grip, pull elbows high and out to mid-chest height only, and stop before wrists turn uncomfortable.',
    ),
    Exercise(
      id: 'ex_lean_away_cable_lateral_raise',
      name: 'Lean-Away Cable Lateral Raise',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.sideDelt),
      ],
      instructions:
          'Hold the rack with your free hand and lean gently away to shift peak tension directly onto the stretched side delt.',
    ),

    // =========================================================================
    // SHOULDERS — Rear Delt (5)
    // =========================================================================
    Exercise(
      id: 'ex_reverse_pec_deck',
      name: 'Reverse Pec Deck',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.rearDelt),
        _s(AnatomyIds.midBack),
      ],
      instructions:
          'Pin chest firmly against the pad, keep arms nearly straight, push outward in a wide arc thinking "hands to the walls".',
    ),
    Exercise(
      id: 'ex_rear_delt_cable_fly',
      name: 'Rear Delt Cable Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.rearDelt),
        _s(AnatomyIds.midBack),
      ],
      instructions:
          'Cross high pulleys without attachments, step back, and pull diagonally backward keeping shoulders depressed.',
    ),
    Exercise(
      id: 'ex_bent_over_rear_delt_fly',
      name: 'Bent-Over Dumbbell Rear Delt Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.rearDelt),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.lowerBack),
      ],
      instructions:
          'Hinge torso near parallel, let dumbbells hang under shoulders, swing arms out softly to the sides without bouncing torso.',
    ),
    Exercise(
      id: 'ex_face_pull',
      name: 'Face Pull',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.rearDelt),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Pull a rope attachment toward your forehead while externally rotating forearms so thumbs finish pointing behind you.',
    ),
    Exercise(
      id: 'ex_chest_supported_rear_delt_row',
      name: 'Chest-Supported Rear Delt Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.rearDelt),
        _s(AnatomyIds.midBack),
      ],
      instructions:
          'Lie chest-down on a 30° bench, flare elbows to roughly 60–75°, row wide and pause at peak contraction.',
    ),

    // =========================================================================
    // CHEST — Upper Chest (5)
    // =========================================================================
    Exercise(
      id: 'ex_incline_db_press',
      name: 'Incline Dumbbell Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.upperChest),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Set bench to 15–30° (not steep 45°), retract shoulder blades, lower dumbbells deep to the upper chest, and press upward.',
    ),
    Exercise(
      id: 'ex_incline_barbell_bench',
      name: 'Incline Barbell Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.upperChest),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Keep upper back tight on a 30° incline, touch bar just below the collarbone with controlled elbows, drive evenly to lockout.',
    ),
    Exercise(
      id: 'ex_low_to_high_cable_fly',
      name: 'Low-to-High Cable Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.upperChest),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Set cables at the lowest notch, scoop arms upward and inward in a hugging arc finishing palms-up near eye level.',
    ),
    Exercise(
      id: 'ex_incline_machine_chest_press',
      name: 'Incline Machine Chest Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.upperChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Adjust seat so handles align with upper chest, keep scapulae pinned back, control deep stretch at the bottom of each rep.',
    ),
    Exercise(
      id: 'ex_reverse_grip_bench_press',
      name: 'Reverse-Grip Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.upperChest),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Use a spotter and safeties; hold bar supinated wider than shoulders, tuck elbows close, lower smoothly to mid-sternum.',
    ),

    // =========================================================================
    // CHEST — Mid Chest (6)
    // =========================================================================
    Exercise(
      id: 'ex_flat_barbell_bench',
      name: 'Flat Barbell Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.upperChest),
        _s(AnatomyIds.lowerChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Pin shoulder blades down and back, maintain gentle leg drive, lower to lower sternum with control, and press back toward shoulders.',
    ),
    Exercise(
      id: 'ex_flat_db_bench',
      name: 'Flat Dumbbell Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.upperChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Drop dumbbells slightly deeper than bar path for a stronger pec stretch; converge smoothly above chest without clanking.',
    ),
    Exercise(
      id: 'ex_machine_chest_press',
      name: 'Machine Chest Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Align handles with mid-chest, stay planted against the backrest, push through palms and squeeze pecs hard at peak.',
    ),
    Exercise(
      id: 'ex_seated_cable_chest_fly',
      name: 'Seated Cable Chest Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Keep chest proud and slight elbow bend fixed; sweep hands together in front of your sternum and slowly open into a deep stretch.',
    ),
    Exercise(
      id: 'ex_db_chest_fly',
      name: 'Dumbbell Chest Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.upperChest),
      ],
      instructions:
          'Open arms wide with soft elbows until pecs feel a firm stretch, then sweep dumbbells back up over mid-chest.',
    ),
    Exercise(
      id: 'ex_push_up',
      name: 'Push-Up',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Hold a rigid plank line, keep elbows angled ~45° from ribs, touch chest close to floor, and press fully into shoulder protraction.',
    ),

    // =========================================================================
    // CHEST — Lower Chest (5)
    // =========================================================================
    Exercise(
      id: 'ex_weighted_dips',
      name: 'Weighted Dips',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.lowerChest),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Lean torso forward 20–30°, flare elbows slightly, descend to a comfortable pec stretch, and drive smoothly up.',
    ),
    Exercise(
      id: 'ex_decline_barbell_bench',
      name: 'Decline Barbell Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.lowerChest),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Lock feet snugly on a modest decline bench, lower bar to lower pec line with control, press directly above shoulders.',
    ),
    Exercise(
      id: 'ex_high_to_low_cable_fly',
      name: 'High-to-Low Cable Fly',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.lowerChest),
        _s(AnatomyIds.midChest),
      ],
      instructions:
          'Stand ahead of high pulleys, lean forward slightly, sweep hands down and across in front of your hips to squeeze lower fibers.',
    ),
    Exercise(
      id: 'ex_decline_db_press',
      name: 'Decline Dumbbell Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.lowerChest),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Keep shoulders pinned back on the decline pad, lower deep beside lower chest, and drive upward smoothly.',
    ),
    Exercise(
      id: 'ex_chest_machine_dip',
      name: 'Seated Chest Dip Machine',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.lowerChest),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Use the wide grip handles, tilt chest forward slightly, depress shoulders down away from ears, and press smoothly downward.',
    ),

    // =========================================================================
    // BACK — Lats (6)
    // =========================================================================
    Exercise(
      id: 'ex_pull_up',
      name: 'Pull-Up',
      movementPattern: MovementPattern.verticalPull,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.bicepsShort),
        _s(AnatomyIds.brachialis),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Start from a full dead hang, initiate by pulling shoulder blades down, drive elbows into pockets until chin clears the bar.',
    ),
    Exercise(
      id: 'ex_lat_pulldown',
      name: 'Lat Pulldown',
      movementPattern: MovementPattern.verticalPull,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.bicepsShort),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Grip just outside shoulder width, keep chest proud with minimal torso swing, pull bar to upper sternum, return to full stretch.',
    ),
    Exercise(
      id: 'ex_neutral_grip_lat_pulldown',
      name: 'Neutral-Grip Lat Pulldown',
      movementPattern: MovementPattern.verticalPull,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.brachialis),
        _s(AnatomyIds.bicepsLong),
        _s(AnatomyIds.midBack),
      ],
      instructions:
          'Use a V-bar or parallel handles to track elbows straight down along your ribs for maximum lat leverage and lower stretch.',
    ),
    Exercise(
      id: 'ex_straight_arm_pulldown',
      name: 'Straight-Arm Cable Pulldown',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.tricepsLong),
      ],
      instructions:
          'Hinge gently at hips with soft fixed elbows, sweep the bar from eye level to your thighs using pure shoulder extension.',
    ),
    Exercise(
      id: 'ex_single_arm_db_row',
      name: 'Single-Arm Dumbbell Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.rearDelt),
        _s(AnatomyIds.bicepsShort),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Brace free hand on a bench, let shoulder protract into a stretch at the bottom, and arc dumbbell back toward your hip pocket.',
    ),
    Exercise(
      id: 'ex_meadows_row',
      name: 'Meadows Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.barbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.lats),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.rearDelt),
      ],
      instructions:
          'Stand perpendicular to a landmine sleeve, pull elbow high and tight with straps if needed for a massive lat stretch and contraction.',
    ),

    // =========================================================================
    // BACK — Upper Traps (5)
    // =========================================================================
    Exercise(
      id: 'ex_barbell_shrug',
      name: 'Barbell Shrug',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.upperTraps),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Keep arms straight and torso upright; elevate shoulders straight toward ears, pause 1 second at top, and lower slowly.',
    ),
    Exercise(
      id: 'ex_db_shrug',
      name: 'Dumbbell Shrug',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.upperTraps),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Hold dumbbells slightly at your sides, lift shoulders upward without rolling them forward or back, pause at peak.',
    ),
    Exercise(
      id: 'ex_trap_bar_shrug',
      name: 'Trap Bar Shrug',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.upperTraps),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Neutral handles center the load along your midline; shrug cleanly upward with straight elbows and controlled tempo.',
    ),
    Exercise(
      id: 'ex_rack_pull',
      name: 'Rack Pull',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.upperTraps),
        _s(AnatomyIds.lowerBack),
        _s(AnatomyIds.midBack),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Set pins around knee height, lock lats tight, drive hips into the bar, and finish tall without hyperextending the spine.',
    ),
    Exercise(
      id: 'ex_farmers_carry',
      name: "Farmer's Carry",
      movementPattern: MovementPattern.carry,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.upperTraps),
        _s(AnatomyIds.forearmFlexors),
        _s(AnatomyIds.obliques),
        _s(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Pick up heavy dumbbells or trap handles, pack shoulders down and tall, take brisk controlled steps while bracing the midline.',
    ),

    // =========================================================================
    // BACK — Mid Back (5)
    // =========================================================================
    Exercise(
      id: 'ex_chest_supported_row',
      name: 'Chest-Supported Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.midBack),
        _s(AnatomyIds.lats),
        _s(AnatomyIds.rearDelt),
        _s(AnatomyIds.bicepsShort),
      ],
      instructions:
          'Plant sternum on the pad, flare elbows ~45–60°, let shoulder blades glide forward on the stretch, then squeeze them hard together.',
    ),
    Exercise(
      id: 'ex_barbell_row',
      name: 'Barbell Bent-Over Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.midBack),
        _s(AnatomyIds.lats),
        _s(AnatomyIds.lowerBack),
        _s(AnatomyIds.rearDelt),
        _s(AnatomyIds.bicepsShort),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Hinge to ~45° with braced lower back, pull bar cleanly to lower ribs/upper abdomen while squeezing scapulae tightly.',
    ),
    Exercise(
      id: 'ex_seated_cable_row',
      name: 'Seated Cable Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.midBack),
        _s(AnatomyIds.lats),
        _s(AnatomyIds.rearDelt),
        _s(AnatomyIds.bicepsShort),
      ],
      instructions:
          'Sit tall with knees slightly bent, allow shoulders to protract forward cleanly on the eccentric, then retract and pull to navel.',
    ),
    Exercise(
      id: 'ex_t_bar_row',
      name: 'T-Bar Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.midBack),
        _s(AnatomyIds.lats),
        _s(AnatomyIds.rearDelt),
        _s(AnatomyIds.upperTraps),
      ],
      instructions:
          'Keep torso steady on the chest pad (or strong hip hinge), drive elbows back and squeeze shoulder blades together for a full beat.',
    ),
    Exercise(
      id: 'ex_seal_row',
      name: 'Seal Row',
      movementPattern: MovementPattern.horizontalPull,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.midBack),
        _s(AnatomyIds.lats),
        _s(AnatomyIds.rearDelt),
      ],
      instructions:
          'Lie flat on an elevated bench to eliminate momentum and lower-back fatigue; row bar cleanly to the underside of the bench.',
    ),

    // =========================================================================
    // BACK — Lower Back (4)
    // =========================================================================
    Exercise(
      id: 'ex_back_extension',
      name: '45° Back Extension',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.lowerBack),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
      ],
      instructions:
          'Hinge smoothly over the pad until torso drops near vertical, extend back up to a straight neutral spine without overarching.',
    ),
    Exercise(
      id: 'ex_conventional_deadlift',
      name: 'Conventional Deadlift',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.lowerBack),
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.upperTraps),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Pull slack out of the bar over mid-foot, brace lats and core hard, push the floor away with legs, and lock hips out tall.',
    ),
    Exercise(
      id: 'ex_good_morning',
      name: 'Barbell Good Morning',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.lowerBack),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.gluteMax),
      ],
      instructions:
          'Keep bar snug across upper back, soft knee bend, push hips straight back while maintaining a flat neutral torso.',
    ),
    Exercise(
      id: 'ex_reverse_hyperextension',
      name: 'Reverse Hyperextension',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.lowerBack),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
      ],
      instructions:
          'Anchor torso firmly on the pad and swing legs upward smoothly via glutes and spinal erectors without aggressive momentum.',
    ),

    // =========================================================================
    // BICEPS — Long Head (4)
    // =========================================================================
    Exercise(
      id: 'ex_incline_db_curl',
      name: 'Incline Dumbbell Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.bicepsLong),
        _s(AnatomyIds.bicepsShort),
        _s(AnatomyIds.brachialis),
      ],
      instructions:
          'Set bench to 45–60°, let arms hang vertically behind your torso for deep long-head stretch, curl without drifting elbows forward.',
    ),
    Exercise(
      id: 'ex_behind_body_cable_curl',
      name: 'Behind-the-Body Cable Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.bicepsLong),
        _s(AnatomyIds.bicepsShort),
      ],
      instructions:
          'Step forward away from a low pulley so your elbow sits behind your torso, then curl upward keeping upper arm pinned still.',
    ),
    Exercise(
      id: 'ex_drag_curl',
      name: 'Barbell Drag Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.bicepsLong),
        _s(AnatomyIds.brachialis),
      ],
      instructions:
          'Pull elbows straight behind you while dragging the bar vertically along your torso to keep focus off the front delt.',
    ),
    Exercise(
      id: 'ex_bayesian_cable_curl',
      name: 'Bayesian Cable Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.bicepsLong),
        _s(AnatomyIds.bicepsShort),
      ],
      instructions:
          'Align cable slightly lower than shoulder height, take a split stance ahead of the stack, and curl smoothly into full supination.',
    ),

    // =========================================================================
    // BICEPS — Short Head (5)
    // =========================================================================
    Exercise(
      id: 'ex_ez_bar_curl',
      name: 'EZ-Bar Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.ezBar,
      muscleWeights: [
        _p(AnatomyIds.bicepsShort),
        _s(AnatomyIds.bicepsLong),
        _s(AnatomyIds.brachialis),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Use the angled grip to save wrists, lock elbows gently near ribs, curl smoothly without leaning back, lower to full extension.',
    ),
    Exercise(
      id: 'ex_preacher_curl',
      name: 'Preacher Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.ezBar,
      muscleWeights: [
        _p(AnatomyIds.bicepsShort),
        _s(AnatomyIds.brachialis),
      ],
      instructions:
          'Wedge armpits snugly against top of pad, stop just shy of hyperextension at bottom, and curl smoothly without lifting elbows.',
    ),
    Exercise(
      id: 'ex_concentration_curl',
      name: 'Concentration Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.bicepsShort),
        _s(AnatomyIds.bicepsLong),
      ],
      instructions:
          'Brace upper arm inside your thigh, rotate pinky upward as you curl for maximal supination and inner peak tension.',
    ),
    Exercise(
      id: 'ex_spider_curl',
      name: 'Spider Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.bicepsShort),
        _s(AnatomyIds.bicepsLong),
      ],
      instructions:
          'Lean chest-down on a 45° incline bench letting arms hang directly vertical, squeeze hard at the top of each controlled rep.',
    ),
    Exercise(
      id: 'ex_wide_grip_barbell_curl',
      name: 'Wide-Grip Barbell Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.bicepsShort),
        _s(AnatomyIds.bicepsLong),
      ],
      instructions:
          'Grab slightly wider than shoulder width to bias the short head, keep torso rigid, and lower all the way down.',
    ),

    // =========================================================================
    // BICEPS — Brachialis (4)
    // =========================================================================
    Exercise(
      id: 'ex_hammer_curl',
      name: 'Hammer Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.brachialis),
        _s(AnatomyIds.bicepsLong),
        _s(AnatomyIds.forearmExtensors),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Keep palms facing each other (neutral grip), pin elbows close to sides, curl straight upward and control the descent.',
    ),
    Exercise(
      id: 'ex_cross_body_hammer_curl',
      name: 'Cross-Body Hammer Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.brachialis),
        _s(AnatomyIds.bicepsLong),
        _s(AnatomyIds.forearmExtensors),
      ],
      instructions:
          'Curl each dumbbell diagonally up toward the opposite shoulder with a neutral grip for focused brachialis loading.',
    ),
    Exercise(
      id: 'ex_rope_hammer_curl',
      name: 'Cable Rope Hammer Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.brachialis),
        _s(AnatomyIds.bicepsLong),
        _s(AnatomyIds.forearmExtensors),
      ],
      instructions:
          'Attach rope to low pulley, keep thumbs pointing up throughout, curl continuously for constant cable resistance.',
    ),
    Exercise(
      id: 'ex_reverse_ez_curl',
      name: 'Reverse EZ-Bar Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.ezBar,
      muscleWeights: [
        _p(AnatomyIds.brachialis),
        _p(AnatomyIds.forearmExtensors),
        _s(AnatomyIds.bicepsLong),
      ],
      instructions:
          'Grip bar overhand (palms down), keep wrists flat rather than collapsing back, and curl smoothly to build arm thickness and top forearm.',
    ),

    // =========================================================================
    // TRICEPS — Long Head (4)
    // =========================================================================
    Exercise(
      id: 'ex_overhead_cable_triceps_ext',
      name: 'Overhead Cable Triceps Extension',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.tricepsLong),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Face away from a low-to-mid pulley with elbows bent behind your head; extend cleanly overhead to stretch and contract the long head.',
    ),
    Exercise(
      id: 'ex_overhead_db_triceps_ext',
      name: 'Overhead Dumbbell Triceps Extension',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.tricepsLong),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Cup the top plate of one heavy dumbbell overhead, keep elbows tucked forward, lower deep behind your head and extend fully.',
    ),
    Exercise(
      id: 'ex_ez_skull_crusher',
      name: 'EZ-Bar Skull Crusher',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.ezBar,
      muscleWeights: [
        _p(AnatomyIds.tricepsLong),
        _s(AnatomyIds.tricepsLatMed),
      ],
      instructions:
          'Angle upper arms slightly backward past vertical so tension stays on the long head at lockout; lower behind the crown of your head.',
    ),
    Exercise(
      id: 'ex_jm_press',
      name: 'JM Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.tricepsLong),
        _s(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.midChest),
      ],
      instructions:
          'Hybrid of close-grip bench and skull crusher: keep grip narrow, lower bar toward neck/upper chest by bending elbows sharply, then extend.',
    ),

    // =========================================================================
    // TRICEPS — Lateral & Medial Head (5)
    // =========================================================================
    Exercise(
      id: 'ex_rope_triceps_pushdown',
      name: 'Rope Triceps Pushdown',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.tricepsLong),
      ],
      instructions:
          'Pin elbows tight beside ribs, drive hands down and flare the rope outward at the bottom to lock out the lateral and medial heads.',
    ),
    Exercise(
      id: 'ex_straight_bar_pushdown',
      name: 'Straight-Bar Triceps Pushdown',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.tricepsLong),
      ],
      instructions:
          'Stand close to the stack with a slight forward lean, hinge solely at the elbows, and control the bar back up to chest height.',
    ),
    Exercise(
      id: 'ex_close_grip_bench',
      name: 'Close-Grip Bench Press',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
        _s(AnatomyIds.tricepsLong),
      ],
      instructions:
          'Take a shoulder-width grip (not ultra-narrow), keep elbows tucked near ribs, lower to lower chest, and drive powerfully to lockout.',
    ),
    Exercise(
      id: 'ex_triceps_dip',
      name: 'Triceps Dip',
      movementPattern: MovementPattern.verticalPush,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.lowerChest),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Stay as upright as possible with elbows tracking straight behind you to shift work squarely onto the triceps.',
    ),
    Exercise(
      id: 'ex_diamond_push_up',
      name: 'Diamond Push-Up',
      movementPattern: MovementPattern.horizontalPush,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.tricepsLatMed),
        _s(AnatomyIds.midChest),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Place hands close beneath the sternum, keep core rigid, elbows grazing your ribs, and press to complete lockout.',
    ),

    // =========================================================================
    // FOREARMS — Flexors (4)
    // =========================================================================
    Exercise(
      id: 'ex_barbell_wrist_curl',
      name: 'Barbell Wrist Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Rest forearms palms-up along a bench, let the bar roll gently down into your fingers, then curl wrists upward tightly.',
    ),
    Exercise(
      id: 'ex_db_wrist_curl',
      name: 'Dumbbell Wrist Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Brace forearm on your thigh palms-up and perform smooth full-ROM wrist curls with a brief pause at the top.',
    ),
    Exercise(
      id: 'ex_dead_hang',
      name: 'Dead Hang',
      movementPattern: MovementPattern.carry,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.forearmFlexors),
        _s(AnatomyIds.lats),
      ],
      instructions:
          'Grip an overhead bar solidly with relaxed shoulders (or slightly active), breathe calmly, and hold until grip approaches failure.',
    ),
    Exercise(
      id: 'ex_plate_pinch_hold',
      name: 'Plate Pinch Hold',
      movementPattern: MovementPattern.carry,
      equipment: EquipmentType.other,
      muscleWeights: [
        _p(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Pinch two smooth plates together by the flat faces with thumb and fingers; stand tall and hold for timed isometric sets.',
    ),

    // =========================================================================
    // FOREARMS — Extensors (4)
    // =========================================================================
    Exercise(
      id: 'ex_reverse_barbell_wrist_curl',
      name: 'Reverse Barbell Wrist Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.forearmExtensors),
      ],
      instructions:
          'Rest forearms palms-down on a bench with wrists hanging over the edge; raise knuckles smoothly toward the ceiling.',
    ),
    Exercise(
      id: 'ex_reverse_db_wrist_curl',
      name: 'Reverse Dumbbell Wrist Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.forearmExtensors),
      ],
      instructions:
          'Use light dumbbells palms-down on your thigh, control both wrist drop and upward extension without shrugging.',
    ),
    Exercise(
      id: 'ex_reverse_cable_wrist_curl',
      name: 'Reverse Cable Wrist Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.forearmExtensors),
      ],
      instructions:
          'Attach a straight bar to a low pulley, kneel with forearms braced on thighs, and extend wrists upward against constant tension.',
    ),
    Exercise(
      id: 'ex_wrist_roller_extensor',
      name: 'Wrist Roller (Extensor)',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.other,
      muscleWeights: [
        _p(AnatomyIds.forearmExtensors),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Hold the roller straight ahead at chest height, roll the weight plate upward by alternating wrist extension smoothly.',
    ),

    // =========================================================================
    // ABS — Rectus Abdominis (5)
    // =========================================================================
    Exercise(
      id: 'ex_cable_crunch',
      name: 'Cable Crunch',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.rectusAbdominis),
        _s(AnatomyIds.obliques),
      ],
      instructions:
          'Kneel with rope anchored beside temples, lock hips stationary, and curl ribcage down toward pelvis via spinal flexion.',
    ),
    Exercise(
      id: 'ex_hanging_leg_raise',
      name: 'Hanging Leg Raise',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.rectusAbdominis),
        _s(AnatomyIds.obliques),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Actively curl your pelvis upward toward your ribs rather than just swinging legs; lower slowly to prevent sway.',
    ),
    Exercise(
      id: 'ex_ab_wheel_rollout',
      name: 'Ab Wheel Rollout',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.other,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.rectusAbdominis),
        _s(AnatomyIds.obliques),
        _s(AnatomyIds.lats),
      ],
      instructions:
          'Tuck tailbone under slightly before rolling out; extend only as far as you can keep your lower back from sagging.',
    ),
    Exercise(
      id: 'ex_decline_weighted_crunch',
      name: 'Decline Weighted Crunch',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.bodyweight,
      muscleWeights: [
        _p(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Hold a plate close to your upper chest, round spine smoothly up and down without pulling on your neck.',
    ),
    Exercise(
      id: 'ex_plank',
      name: 'Plank',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.rectusAbdominis),
        _s(AnatomyIds.obliques),
        _s(AnatomyIds.frontDelt),
      ],
      instructions:
          'Stack elbows directly beneath shoulders, squeeze glutes, pull elbows toward toes isometrically, and keep spine flat.',
    ),

    // =========================================================================
    // ABS — Obliques (5)
    // =========================================================================
    Exercise(
      id: 'ex_cable_woodchop',
      name: 'Cable Woodchop',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.obliques),
        _s(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Keep arms relatively straight and pivot through the ribcage and trail hip diagonally from high to low with controlled return.',
    ),
    Exercise(
      id: 'ex_pallof_press',
      name: 'Pallof Press',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.obliques),
        _s(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Stand sideways to a chest-height cable, press straight forward while resisting rotation, hold 2 seconds per rep.',
    ),
    Exercise(
      id: 'ex_side_plank',
      name: 'Side Plank',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.bodyweight,
      isUnilateral: true,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.obliques),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Drive bottom forearm straight into the floor, stack hips and shoulders cleanly in one plane without sagging downward.',
    ),
    Exercise(
      id: 'ex_russian_twist',
      name: 'Weighted Russian Twist',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.other,
      muscleWeights: [
        _p(AnatomyIds.obliques),
        _s(AnatomyIds.rectusAbdominis),
      ],
      instructions:
          'Lean back at ~45° with braced spine, rotate shoulders side to side purposefully rather than waving only your arms.',
    ),
    Exercise(
      id: 'ex_hanging_oblique_knee_raise',
      name: 'Hanging Oblique Knee Raise',
      movementPattern: MovementPattern.core,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.obliques),
        _s(AnatomyIds.rectusAbdominis),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Curl knees upward and diagonally toward each shoulder alternately, squeezing side abs cleanly at the peak.',
    ),

    // =========================================================================
    // GLUTES — Glute Max (5)
    // =========================================================================
    Exercise(
      id: 'ex_barbell_hip_thrust',
      name: 'Barbell Hip Thrust',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Rest upper back on bench, keep chin tucked and ribs stacked, drive through heels until shins are vertical and squeeze glutes hard.',
    ),
    Exercise(
      id: 'ex_machine_hip_thrust',
      name: 'Machine Hip Thrust',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Strap hips snugly, tuck pelvis slightly at lockout without overarching the lower back, pause 1 second at peak contraction.',
    ),
    Exercise(
      id: 'ex_glute_bridge',
      name: 'Barbell Glute Bridge',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
      ],
      instructions:
          'Lie flat on floor with knees bent ~90°, drive through heels straight upward to full hip extension while bracing abs.',
    ),
    Exercise(
      id: 'ex_cable_pull_through',
      name: 'Cable Pull-Through',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.cable,
      muscleWeights: [
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.lowerBack),
      ],
      instructions:
          'Face away from a low rope pulley, push hips straight back into a deep hinge with neutral spine, snap hips forward to stand tall.',
    ),
    Exercise(
      id: 'ex_glute_step_up',
      name: 'Dumbbell Step-Up',
      movementPattern: MovementPattern.lunge,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Lean torso slightly forward over the working leg, push solely through the lead heel without bouncing off the back foot.',
    ),

    // =========================================================================
    // GLUTES — Glute Medius (4)
    // =========================================================================
    Exercise(
      id: 'ex_cable_hip_abduction',
      name: 'Cable Hip Abduction',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.gluteMed),
        _s(AnatomyIds.gluteMax),
      ],
      instructions:
          'Clip ankle cuff to a low pulley, hold upright to frame, sweep working leg straight out and slightly back keeping toes neutral.',
    ),
    Exercise(
      id: 'ex_seated_hip_abduction_machine',
      name: 'Seated Hip Abduction Machine',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.gluteMed),
        _s(AnatomyIds.gluteMax),
      ],
      instructions:
          'Sit tall or hinge slightly forward, press knees smoothly outward through full ROM, hold briefly before controlling back in.',
    ),
    Exercise(
      id: 'ex_lateral_band_walk',
      name: 'Lateral Band Walk',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.band,
      muscleWeights: [
        _p(AnatomyIds.gluteMed),
      ],
      instructions:
          'Place loop band around ankles or knees, hold a quarter squat, step sideways keeping constant tension and knees tracking over toes.',
    ),
    Exercise(
      id: 'ex_side_lying_hip_abduction',
      name: 'Side-Lying Hip Abduction',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.bodyweight,
      isUnilateral: true,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.gluteMed),
      ],
      instructions:
          'Lie on your side with hips stacked vertical, raise top leg straight up slightly behind midline leading with the heel.',
    ),

    // =========================================================================
    // QUADS — Rectus Femoris (4)
    // =========================================================================
    Exercise(
      id: 'ex_leg_extension',
      name: 'Leg Extension',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.rectusFemoris),
        _s(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.vastusMedialis),
      ],
      instructions:
          'Keep hips pinned into the seat, fully straighten knees for a hard peak squeeze, and lower smoothly into a deep knee bend.',
    ),
    Exercise(
      id: 'ex_sissy_squat',
      name: 'Sissy Squat',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.rectusFemoris),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.vastusLateralis),
      ],
      instructions:
          'Hold a sturdy upright for balance, keep hips fully locked straight while shifting knees forward and lowering smoothly under control.',
    ),
    Exercise(
      id: 'ex_reverse_nordic',
      name: 'Reverse Nordic Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.rectusFemoris),
        _s(AnatomyIds.vastusMedialis),
      ],
      instructions:
          'Kneel tall with hips locked straight and glutes braced; hinge backward from knees only as far as you can smoothly extend back up.',
    ),
    Exercise(
      id: 'ex_single_leg_extension',
      name: 'Single-Leg Extension',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.rectusFemoris),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.vastusLateralis),
      ],
      instructions:
          'Work one leg at a time to eliminate left-right quad discrepancies; control the full 2–3 second eccentric.',
    ),

    // =========================================================================
    // QUADS — Vastus Lateralis (5)
    // =========================================================================
    Exercise(
      id: 'ex_barbell_back_squat',
      name: 'Barbell Back Squat',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.vastusLateralis),
        _p(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.lowerBack),
        _s(AnatomyIds.rectusFemoris),
      ],
      instructions:
          'Brace core 360°, sit down between knees to full depth keeping heels glued down, and drive straight up maintaining chest angle.',
    ),
    Exercise(
      id: 'ex_leg_press',
      name: 'Leg Press',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.rectusFemoris),
      ],
      instructions:
          'Keep lower back glued flat against the pad, lower sled as deep as pelvis stays anchored, and drive without locking knees hard.',
    ),
    Exercise(
      id: 'ex_hack_squat',
      name: 'Hack Squat',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.vastusLateralis),
        _p(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.rectusFemoris),
      ],
      instructions:
          'Place feet low-to-mid on platform shoulder-width apart, sink smoothly into full knee flexion, and power up steadily.',
    ),
    Exercise(
      id: 'ex_front_squat',
      name: 'Barbell Front Squat',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.rectusFemoris),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.midBack),
      ],
      instructions:
          'Keep elbows high to create a stable anterior shelf, stay torso-upright throughout, and drive knees smoothly forward over toes.',
    ),
    Exercise(
      id: 'ex_goblet_squat',
      name: 'Goblet Squat',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.kettlebell,
      muscleWeights: [
        _p(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.gluteMax),
      ],
      instructions:
          'Hold weight snug beneath chin, descend deep keeping elbows inside knees, pause briefly in the hole, and stand tall.',
    ),

    // =========================================================================
    // QUADS — Vastus Medialis (4)
    // =========================================================================
    Exercise(
      id: 'ex_bulgarian_split_squat',
      name: 'Bulgarian Split Squat',
      movementPattern: MovementPattern.lunge,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.vastusMedialis),
        _p(AnatomyIds.gluteMax),
        _s(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Elevate rear laces on a bench, drop back knee straight downward tracking front knee over toes, drive evenly through whole foot.',
    ),
    Exercise(
      id: 'ex_walking_lunge',
      name: 'Walking Lunge',
      movementPattern: MovementPattern.lunge,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Take controlled medium strides, lightly kiss back knee to floor, keep torso tall and drive forward through lead heel.',
    ),
    Exercise(
      id: 'ex_heel_elevated_squat',
      name: 'Heel-Elevated Squat',
      movementPattern: MovementPattern.squat,
      equipment: EquipmentType.smithMachine,
      muscleWeights: [
        _p(AnatomyIds.vastusMedialis),
        _s(AnatomyIds.vastusLateralis),
        _s(AnatomyIds.rectusFemoris),
      ],
      instructions:
          'Elevate heels on small wedges or plates to maximize ankle range and knee bend, hammering the VMO through full depth.',
    ),
    Exercise(
      id: 'ex_terminal_knee_extension',
      name: 'Cable Terminal Knee Extension',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.band,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.vastusMedialis),
      ],
      instructions:
          'Loop band securely behind your knee at knee height, step back into tension, bend slightly then press smoothly into firm lockout.',
    ),

    // =========================================================================
    // HAMSTRINGS — Outer / Biceps Femoris (4)
    // =========================================================================
    Exercise(
      id: 'ex_lying_leg_curl',
      name: 'Lying Leg Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
      ],
      instructions:
          'Press hips firmly down into the bench pad so lower back stays flat, curl roller smoothly to glutes, and lower slowly.',
    ),
    Exercise(
      id: 'ex_romanian_deadlift',
      name: 'Romanian Deadlift (RDL)',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.barbell,
      muscleWeights: [
        _p(AnatomyIds.hamstringsOuter),
        _p(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.lowerBack),
        _s(AnatomyIds.forearmFlexors),
      ],
      instructions:
          'Keep soft knees fixed, shave bar closely along thighs while pushing hips straight backward until hamstrings reach full stretch.',
    ),
    Exercise(
      id: 'ex_stiff_leg_deadlift',
      name: 'Stiff-Leg Deadlift',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.lowerBack),
      ],
      instructions:
          'Maintain higher hips and very slight knee bend, keep spine neutral, lower weights deliberately along shins to max hamstring stretch.',
    ),
    Exercise(
      id: 'ex_cable_leg_curl',
      name: 'Cable Hamstring Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.cable,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.hamstringsInner),
      ],
      instructions:
          'Attach ankle strap to low pulley, stabilize torso on a bench, curl heel smoothly toward glute keeping hips motionless.',
    ),

    // =========================================================================
    // HAMSTRINGS — Inner / Semitendinosus & Semimembranosus (4)
    // =========================================================================
    Exercise(
      id: 'ex_seated_leg_curl',
      name: 'Seated Leg Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.hamstringsInner),
        _p(AnatomyIds.hamstringsOuter),
      ],
      instructions:
          'Lock the lap pad down tightly to keep hips flexed (~90°) for maximum hamstring stretch; lean slightly forward for extra leverage.',
    ),
    Exercise(
      id: 'ex_nordic_hamstring_curl',
      name: 'Nordic Hamstring Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.bodyweight,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.hamstringsOuter),
      ],
      instructions:
          'Anchor ankles solidly, keep hips extended straight, lower chest as slowly as possible with hamstrings before gently catching yourself.',
    ),
    Exercise(
      id: 'ex_single_leg_rdl',
      name: 'Single-Leg Romanian Deadlift',
      movementPattern: MovementPattern.hinge,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.gluteMax),
        _s(AnatomyIds.gluteMed),
      ],
      instructions:
          'Hinge smoothly over one slightly bent leg keeping hips square to the floor; feel the deep inner hamstring stretch before standing.',
    ),
    Exercise(
      id: 'ex_swiss_ball_leg_curl',
      name: 'Swiss Ball Hamstring Curl',
      movementPattern: MovementPattern.isolation,
      equipment: EquipmentType.other,
      isBodyweight: true,
      muscleWeights: [
        _p(AnatomyIds.hamstringsInner),
        _s(AnatomyIds.hamstringsOuter),
        _s(AnatomyIds.gluteMax),
      ],
      instructions:
          'Bridge hips tall with heels on the ball, pull ball inward tightly while elevating hips further, then roll out smoothly.',
    ),

    // =========================================================================
    // CALVES — Gastrocnemius (4)
    // =========================================================================
    Exercise(
      id: 'ex_standing_calf_raise',
      name: 'Standing Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.gastrocnemius),
        _s(AnatomyIds.soleus),
      ],
      instructions:
          'Keep knees locked straight, drop heels into a full bottom pause for 2 seconds to kill Achilles bounce, drive up onto big toes.',
    ),
    Exercise(
      id: 'ex_leg_press_calf_press',
      name: 'Leg Press Calf Press',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.gastrocnemius),
        _s(AnatomyIds.soleus),
      ],
      instructions:
          'Place balls of feet on the bottom lip of the sled, keep legs straight, control full ankle stretch and drive hard to peak.',
    ),
    Exercise(
      id: 'ex_donkey_calf_raise',
      name: 'Donkey Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.gastrocnemius),
        _s(AnatomyIds.soleus),
      ],
      instructions:
          'Hinge torso flat to stretch the posterior chain and gastrocnemius further, pause at the bottom and peak without bouncing.',
    ),
    Exercise(
      id: 'ex_single_leg_standing_calf_raise',
      name: 'Single-Leg Standing Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.gastrocnemius),
        _s(AnatomyIds.soleus),
      ],
      instructions:
          'Stand on a step edge holding a dumbbell on the working side, brace gently with free hand, complete slow full-range reps.',
    ),

    // =========================================================================
    // CALVES — Soleus (4)
    // =========================================================================
    Exercise(
      id: 'ex_seated_calf_raise',
      name: 'Seated Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.machine,
      muscleWeights: [
        _p(AnatomyIds.soleus),
        _s(AnatomyIds.gastrocnemius),
      ],
      instructions:
          'Knees bent at 90° disengage the gastrocnemius so the soleus takes over. Pause deep at bottom, push smoothly to top.',
    ),
    Exercise(
      id: 'ex_smith_bent_knee_calf_raise',
      name: 'Smith Machine Bent-Knee Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.smithMachine,
      muscleWeights: [
        _p(AnatomyIds.soleus),
      ],
      instructions:
          'Sit on a bench with bar padded across lower thighs and toes on plates; perform slow paused plantarflexion reps.',
    ),
    Exercise(
      id: 'ex_single_leg_seated_calf_raise',
      name: 'Single-Leg Seated Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.dumbbell,
      isUnilateral: true,
      muscleWeights: [
        _p(AnatomyIds.soleus),
      ],
      instructions:
          'Sit tall with foot perched on a low step, balance a heavy dumbbell over the knee, control deep bottom stretch every rep.',
    ),
    Exercise(
      id: 'ex_bent_knee_db_calf_raise',
      name: 'Bent-Knee Dumbbell Calf Raise',
      movementPattern: MovementPattern.calfRaise,
      equipment: EquipmentType.dumbbell,
      muscleWeights: [
        _p(AnatomyIds.soleus),
      ],
      instructions:
          'Sit with both dumbbells resting directly above knees, toes on weight plates, drive smoothly through balls of feet and pause.',
    ),
  ];
}
