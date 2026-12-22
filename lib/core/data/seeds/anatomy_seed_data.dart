import '../../domain/anatomy_ids.dart';
import '../../domain/entities/anatomy_entities.dart';

/// Canonical seed definitions for all 11 major muscle groups and 28 sub-muscles.
abstract final class AnatomySeedData {
  static const List<MuscleGroup> muscleGroups = [
    MuscleGroup(
      id: AnatomyIds.shoulders,
      name: 'Shoulders',
      shortDescription:
          'Three distinct heads powering pressing strength, V-taper width, and rear shoulder posture.',
      sortOrder: 1,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.chest,
      name: 'Chest',
      shortDescription:
          'Upper, mid, and lower sternocostal fibers driving horizontal and diagonal arm adduction.',
      sortOrder: 2,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.back,
      name: 'Back',
      shortDescription:
          'Lats for width, mid back for scapular thickness, upper traps, and spinal erectors.',
      sortOrder: 3,
      isAnteriorDefault: false,
    ),
    MuscleGroup(
      id: AnatomyIds.biceps,
      name: 'Biceps',
      shortDescription:
          'Long head peak, short head inner width, and underlying brachialis elbow-flexor thickness.',
      sortOrder: 4,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.triceps,
      name: 'Triceps',
      shortDescription:
          'Makes up roughly two-thirds of upper arm mass; long head needs overhead stretch.',
      sortOrder: 5,
      isAnteriorDefault: false,
    ),
    MuscleGroup(
      id: AnatomyIds.forearms,
      name: 'Forearms',
      shortDescription:
          'Grip flexors and often-ignored wrist extensors stabilizing every heavy pull and press.',
      sortOrder: 6,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.abs,
      name: 'Abs',
      shortDescription:
          'Core flexion, bracing, and rotational control across rectus abdominis and obliques.',
      sortOrder: 7,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.glutes,
      name: 'Glutes',
      shortDescription:
          'The largest muscle group in the body, generating hip power and protecting the lower back.',
      sortOrder: 8,
      isAnteriorDefault: false,
    ),
    MuscleGroup(
      id: AnatomyIds.quads,
      name: 'Quads',
      shortDescription:
          'Four-headed knee extensors driving squat power, outer sweep, and knee stability.',
      sortOrder: 9,
      isAnteriorDefault: true,
    ),
    MuscleGroup(
      id: AnatomyIds.hamstrings,
      name: 'Hamstrings',
      shortDescription:
          'Two distinct jobs: bend the knee (leg curls) and extend the hip (RDLs and hinges).',
      sortOrder: 10,
      isAnteriorDefault: false,
    ),
    MuscleGroup(
      id: AnatomyIds.calves,
      name: 'Calves',
      shortDescription:
          'Straight-knee gastrocnemius for upper diamond shape and bent-knee soleus underneath.',
      sortOrder: 11,
      isAnteriorDefault: false,
    ),
  ];

  static const List<SubMuscle> subMuscles = [
    // 1. Shoulders (48h recovery)
    SubMuscle(
      id: AnatomyIds.frontDelt,
      muscleGroupId: AnatomyIds.shoulders,
      name: 'Front Delt',
      functionCue:
          'Raises the arm forward (shoulder flexion). Heavily recruited in overhead and incline pressing.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 1,
    ),
    SubMuscle(
      id: AnatomyIds.sideDelt,
      muscleGroupId: AnatomyIds.shoulders,
      name: 'Side Delt',
      functionCue:
          'Lifts the arm out to the side (abduction) to build shoulder width and V-taper. Needs direct lateral raises.',
      defaultWeeklyMinSets: 8,
      defaultWeeklyMaxSets: 16,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: true,
      sortOrder: 2,
    ),
    SubMuscle(
      id: AnatomyIds.rearDelt,
      muscleGroupId: AnatomyIds.shoulders,
      name: 'Rear Delt',
      functionCue:
          'Pulls the arm backward (horizontal abduction) and stabilizes posture. The most commonly skipped shoulder head.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 48,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 3,
    ),

    // 2. Chest (60h recovery)
    SubMuscle(
      id: AnatomyIds.upperChest,
      muscleGroupId: AnatomyIds.chest,
      name: 'Upper Chest',
      functionCue:
          'Clavicular fibers angle upward and require 15–30° incline presses or low-to-high flyes to grow fully.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 4,
    ),
    SubMuscle(
      id: AnatomyIds.midChest,
      muscleGroupId: AnatomyIds.chest,
      name: 'Mid Chest',
      functionCue:
          'Sternal fibers drive horizontal adduction across the torso via flat bench presses, machine presses, and flyes.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 5,
    ),
    SubMuscle(
      id: AnatomyIds.lowerChest,
      muscleGroupId: AnatomyIds.chest,
      name: 'Lower Chest',
      functionCue:
          'Costal fibers pull the upper arm down and across; best hit by weighted dips, decline presses, and high-to-low flyes.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 6,
    ),

    // 3. Back (72h recovery)
    SubMuscle(
      id: AnatomyIds.lats,
      muscleGroupId: AnatomyIds.back,
      name: 'Lats',
      functionCue:
          'Drive shoulder extension and adduction to create back width. Pull elbows down and close to your ribs.',
      defaultWeeklyMinSets: 8,
      defaultWeeklyMaxSets: 16,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 7,
    ),
    SubMuscle(
      id: AnatomyIds.upperTraps,
      muscleGroupId: AnatomyIds.back,
      name: 'Upper Traps',
      functionCue:
          'Elevate and upwardly rotate the shoulder blades. Hit directly by shrugs and heavily braced on deadlifts and carries.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 72,
      isFrontSide: true,
      isBackSide: true,
      sortOrder: 8,
    ),
    SubMuscle(
      id: AnatomyIds.midBack,
      muscleGroupId: AnatomyIds.back,
      name: 'Mid Back',
      functionCue:
          'Rhomboids plus mid/lower traps retract the scapulae for upper-back thickness and balanced shoulder posture.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 9,
    ),
    SubMuscle(
      id: AnatomyIds.lowerBack,
      muscleGroupId: AnatomyIds.back,
      name: 'Lower Back',
      functionCue:
          'Spinal erectors extend the torso and brace isometrically under heavy hinges, squats, and back extensions.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 10,
    ),

    // 4. Biceps (60h recovery)
    SubMuscle(
      id: AnatomyIds.bicepsLong,
      muscleGroupId: AnatomyIds.biceps,
      name: 'Biceps (Long Head)',
      functionCue:
          'Builds outer arm peak. Fully stretched when your elbows sit behind the torso, such as incline DB or Bayesian curls.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 11,
    ),
    SubMuscle(
      id: AnatomyIds.bicepsShort,
      muscleGroupId: AnatomyIds.biceps,
      name: 'Biceps (Short Head)',
      functionCue:
          'Adds inner biceps width and fullness. Emphasized when elbows are positioned in front of the body or with a wider grip.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 12,
    ),
    SubMuscle(
      id: AnatomyIds.brachialis,
      muscleGroupId: AnatomyIds.biceps,
      name: 'Brachialis',
      functionCue:
          'Pure elbow flexor sitting underneath the biceps that pushes the arm up for thickness. Best trained with neutral/hammer grips.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 60,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 13,
    ),

    // 5. Triceps (60h recovery)
    SubMuscle(
      id: AnatomyIds.tricepsLong,
      muscleGroupId: AnatomyIds.triceps,
      name: 'Triceps (Long Head)',
      functionCue:
          'Crosses the shoulder joint, so it only hits full stretch during overhead triceps extensions — pushdowns alone miss it.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 14,
    ),
    SubMuscle(
      id: AnatomyIds.tricepsLatMed,
      muscleGroupId: AnatomyIds.triceps,
      name: 'Triceps (Lateral/Medial)',
      functionCue:
          'Pure elbow extensors driving lockout power and the outer horseshoe contour on pushdowns and close-grip presses.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 60,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 15,
    ),

    // 6. Forearms (48h recovery)
    SubMuscle(
      id: AnatomyIds.forearmFlexors,
      muscleGroupId: AnatomyIds.forearms,
      name: 'Forearm Flexors',
      functionCue:
          'Flex the wrist and power grip strength on heavy pulls, dead hangs, carries, and wrist curls.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 16,
    ),
    SubMuscle(
      id: AnatomyIds.forearmExtensors,
      muscleGroupId: AnatomyIds.forearms,
      name: 'Forearm Extensors',
      functionCue:
          'Extend the wrist and balance the elbow joint. Almost always a 0-set blind spot without reverse curls or reverse wrist curls.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 48,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 17,
    ),

    // 7. Abs (48h recovery)
    SubMuscle(
      id: AnatomyIds.rectusAbdominis,
      muscleGroupId: AnatomyIds.abs,
      name: 'Rectus Abdominis',
      functionCue:
          'Flexes the spine (bringing ribs toward pelvis) and resists extension. Progressive loaded crunches build thicker abs.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 18,
    ),
    SubMuscle(
      id: AnatomyIds.obliques,
      muscleGroupId: AnatomyIds.abs,
      name: 'Obliques',
      functionCue:
          'Control trunk rotation and resist lateral bending. Built with woodchops, Pallof presses, and side planks.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 48,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 19,
    ),

    // 8. Glutes (72h recovery)
    SubMuscle(
      id: AnatomyIds.gluteMax,
      muscleGroupId: AnatomyIds.glutes,
      name: 'Glute Max',
      functionCue:
          'The largest muscle in the body. Powers hip extension, protects the lower back, and thrives on thrusts, squats, and hinges.',
      defaultWeeklyMinSets: 8,
      defaultWeeklyMaxSets: 16,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 20,
    ),
    SubMuscle(
      id: AnatomyIds.gluteMed,
      muscleGroupId: AnatomyIds.glutes,
      name: 'Glute Medius',
      functionCue:
          'Abducts the hip and prevents knee cave during single-leg work. Frequently missed without abduction or lateral band work.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 12,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 21,
    ),

    // 9. Quads (72h recovery)
    SubMuscle(
      id: AnatomyIds.rectusFemoris,
      muscleGroupId: AnatomyIds.quads,
      name: 'Rectus Femoris',
      functionCue:
          'Crosses both hip and knee, so squats alone under-stimulate it — add leg extensions or reverse Nordics for full growth.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 72,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 22,
    ),
    SubMuscle(
      id: AnatomyIds.vastusLateralis,
      muscleGroupId: AnatomyIds.quads,
      name: 'Vastus Lateralis',
      functionCue:
          'Forms the outer thigh sweep and delivers heavy knee-extension drive on squats, hack squats, and leg presses.',
      defaultWeeklyMinSets: 8,
      defaultWeeklyMaxSets: 16,
      recoveryHoursBase: 72,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 23,
    ),
    SubMuscle(
      id: AnatomyIds.vastusMedialis,
      muscleGroupId: AnatomyIds.quads,
      name: 'Vastus Medialis',
      functionCue:
          'Teardrop (VMO) above the inner knee. Responds best to full-depth knee flexion and split squats.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 72,
      isFrontSide: true,
      isBackSide: false,
      sortOrder: 24,
    ),

    // 10. Hamstrings (72h recovery)
    SubMuscle(
      id: AnatomyIds.hamstringsOuter,
      muscleGroupId: AnatomyIds.hamstrings,
      name: 'Hamstrings (Outer)',
      functionCue:
          'Biceps femoris performs two jobs: hip extension (RDLs) and knee flexion (lying/seated leg curls). Train both.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 25,
    ),
    SubMuscle(
      id: AnatomyIds.hamstringsInner,
      muscleGroupId: AnatomyIds.hamstrings,
      name: 'Hamstrings (Inner)',
      functionCue:
          'Semitendinosus and semimembranosus pair hip extension with knee flexion; seated leg curls hit their longest stretched position.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 72,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 26,
    ),

    // 11. Calves (48h recovery)
    SubMuscle(
      id: AnatomyIds.gastrocnemius,
      muscleGroupId: AnatomyIds.calves,
      name: 'Gastrocnemius',
      functionCue:
          'Crosses the knee, so train it with straight knees (standing or leg-press calf raises) using a full 2-second bottom stretch.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 48,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 27,
    ),
    SubMuscle(
      id: AnatomyIds.soleus,
      muscleGroupId: AnatomyIds.calves,
      name: 'Soleus',
      functionCue:
          'Lies beneath the gastrocnemius and only takes over with bent knees (seated calf raises). Classic 0-set blind spot.',
      defaultWeeklyMinSets: 6,
      defaultWeeklyMaxSets: 14,
      recoveryHoursBase: 48,
      isFrontSide: false,
      isBackSide: true,
      sortOrder: 28,
    ),
  ];
}
