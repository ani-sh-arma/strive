/// Standard pose tag for progress photo comparison timelines.
enum PhotoPose {
  front('Front'),
  back('Back'),
  sideLeft('Side Left'),
  sideRight('Side Right');

  const PhotoPose(this.displayName);
  final String displayName;
}

/// Logged body weight and optional body-fat percentage snapshot.
///
/// **Canonical storage rule:** [weightKg] is always stored in SI kilograms.
class BodyWeightLog {
  const BodyWeightLog({
    required this.id,
    required this.loggedAt,
    required this.weightKg,
    this.bodyFatPercent,
    this.notes,
  });

  final String id;
  final DateTime loggedAt;
  final double weightKg;
  final double? bodyFatPercent;
  final String? notes;

  BodyWeightLog copyWith({
    String? id,
    DateTime? loggedAt,
    double? weightKg,
    double? bodyFatPercent,
    bool clearBodyFatPercent = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return BodyWeightLog(
      id: id ?? this.id,
      loggedAt: loggedAt ?? this.loggedAt,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPercent: clearBodyFatPercent
          ? null
          : (bodyFatPercent ?? this.bodyFatPercent),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BodyWeightLog &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          loggedAt == other.loggedAt &&
          weightKg == other.weightKg &&
          bodyFatPercent == other.bodyFatPercent &&
          notes == other.notes;

  @override
  int get hashCode =>
      Object.hash(id, loggedAt, weightKg, bodyFatPercent, notes);
}

/// Body circumference measurement snapshot.
///
/// **Canonical storage rule:** all lengths are stored in SI centimeters (`cm`).
class BodyMeasurementLog {
  const BodyMeasurementLog({
    required this.id,
    required this.loggedAt,
    this.waistCm,
    this.chestCm,
    this.shouldersCm,
    this.leftArmCm,
    this.rightArmCm,
    this.leftThighCm,
    this.rightThighCm,
    this.hipsCm,
    this.neckCm,
    this.calvesCm,
    this.notes,
  });

  final String id;
  final DateTime loggedAt;
  final double? waistCm;
  final double? chestCm;
  final double? shouldersCm;
  final double? leftArmCm;
  final double? rightArmCm;
  final double? leftThighCm;
  final double? rightThighCm;
  final double? hipsCm;
  final double? neckCm;
  final double? calvesCm;
  final String? notes;

  BodyMeasurementLog copyWith({
    String? id,
    DateTime? loggedAt,
    double? waistCm,
    bool clearWaistCm = false,
    double? chestCm,
    bool clearChestCm = false,
    double? shouldersCm,
    bool clearShouldersCm = false,
    double? leftArmCm,
    bool clearLeftArmCm = false,
    double? rightArmCm,
    bool clearRightArmCm = false,
    double? leftThighCm,
    bool clearLeftThighCm = false,
    double? rightThighCm,
    bool clearRightThighCm = false,
    double? hipsCm,
    bool clearHipsCm = false,
    double? neckCm,
    bool clearNeckCm = false,
    double? calvesCm,
    bool clearCalvesCm = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return BodyMeasurementLog(
      id: id ?? this.id,
      loggedAt: loggedAt ?? this.loggedAt,
      waistCm: clearWaistCm ? null : (waistCm ?? this.waistCm),
      chestCm: clearChestCm ? null : (chestCm ?? this.chestCm),
      shouldersCm: clearShouldersCm ? null : (shouldersCm ?? this.shouldersCm),
      leftArmCm: clearLeftArmCm ? null : (leftArmCm ?? this.leftArmCm),
      rightArmCm: clearRightArmCm ? null : (rightArmCm ?? this.rightArmCm),
      leftThighCm: clearLeftThighCm ? null : (leftThighCm ?? this.leftThighCm),
      rightThighCm:
          clearRightThighCm ? null : (rightThighCm ?? this.rightThighCm),
      hipsCm: clearHipsCm ? null : (hipsCm ?? this.hipsCm),
      neckCm: clearNeckCm ? null : (neckCm ?? this.neckCm),
      calvesCm: clearCalvesCm ? null : (calvesCm ?? this.calvesCm),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BodyMeasurementLog &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          loggedAt == other.loggedAt &&
          waistCm == other.waistCm &&
          chestCm == other.chestCm &&
          shouldersCm == other.shouldersCm &&
          leftArmCm == other.leftArmCm &&
          rightArmCm == other.rightArmCm &&
          leftThighCm == other.leftThighCm &&
          rightThighCm == other.rightThighCm &&
          hipsCm == other.hipsCm &&
          neckCm == other.neckCm &&
          calvesCm == other.calvesCm &&
          notes == other.notes;

  @override
  int get hashCode => Object.hash(
        id,
        loggedAt,
        waistCm,
        chestCm,
        shouldersCm,
        leftArmCm,
        rightArmCm,
        leftThighCm,
        rightThighCm,
        hipsCm,
        neckCm,
        calvesCm,
        notes,
      );
}

/// Metadata referencing an on-device progress photo.
class ProgressPhotoMeta {
  const ProgressPhotoMeta({
    required this.id,
    required this.capturedAt,
    required this.pose,
    required this.localPath,
    this.weightKgSnapshot,
    this.notes,
  });

  final String id;
  final DateTime capturedAt;
  final PhotoPose pose;
  final String localPath;
  final double? weightKgSnapshot;
  final String? notes;

  ProgressPhotoMeta copyWith({
    String? id,
    DateTime? capturedAt,
    PhotoPose? pose,
    String? localPath,
    double? weightKgSnapshot,
    bool clearWeightKgSnapshot = false,
    String? notes,
    bool clearNotes = false,
  }) {
    return ProgressPhotoMeta(
      id: id ?? this.id,
      capturedAt: capturedAt ?? this.capturedAt,
      pose: pose ?? this.pose,
      localPath: localPath ?? this.localPath,
      weightKgSnapshot: clearWeightKgSnapshot
          ? null
          : (weightKgSnapshot ?? this.weightKgSnapshot),
      notes: clearNotes ? null : (notes ?? this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressPhotoMeta &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          capturedAt == other.capturedAt &&
          pose == other.pose &&
          localPath == other.localPath &&
          weightKgSnapshot == other.weightKgSnapshot &&
          notes == other.notes;

  @override
  int get hashCode =>
      Object.hash(id, capturedAt, pose, localPath, weightKgSnapshot, notes);
}
