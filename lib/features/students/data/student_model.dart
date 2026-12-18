enum SyncStatus {
  synced,
  pendingCreate,
  pendingUpdate,
  pendingDelete;

  static SyncStatus fromName(String? value) {
    return SyncStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SyncStatus.synced,
    );
  }
}

class StudentModel {
  final String localId;
  final int id;
  final String studentNumber;
  final String fullName;
  final String email;
  final String department;
  final int level;
  final double gpa;
  final bool isActive;
  final DateTime createdAt;
  final SyncStatus syncStatus;

  StudentModel({
    required this.localId,
    required this.id,
    required this.studentNumber,
    required this.fullName,
    required this.email,
    required this.department,
    required this.level,
    required this.gpa,
    required this.isActive,
    required this.createdAt,
    this.syncStatus = SyncStatus.synced,
  });

  static String generateLocalId({int? serverId}) {
    if (serverId != null && serverId > 0) {
      return 'srv_$serverId';
    }
    return 'loc_${DateTime.now().microsecondsSinceEpoch}';
  }

  StudentModel copyWith({
    String? localId,
    int? id,
    String? studentNumber,
    String? fullName,
    String? email,
    String? department,
    int? level,
    double? gpa,
    bool? isActive,
    DateTime? createdAt,
    SyncStatus? syncStatus,
  }) {
    return StudentModel(
      localId: localId ?? this.localId,
      id: id ?? this.id,
      studentNumber: studentNumber ?? this.studentNumber,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      department: department ?? this.department,
      level: level ?? this.level,
      gpa: gpa ?? this.gpa,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    final serverId = (json['id'] as num?)?.toInt() ?? 0;
    return StudentModel(
      localId: generateLocalId(serverId: serverId),
      id: serverId,
      studentNumber: json['studentNumber']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      department: json['department']?.toString() ?? 'IT',
      level: (json['level'] as num?)?.toInt() ?? 4,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      syncStatus: SyncStatus.synced,
    );
  }

  factory StudentModel.fromLocalMap(Map<dynamic, dynamic> map) {
    final serverId = (map['id'] as num?)?.toInt() ?? 0;
    return StudentModel(
      localId: map['localId']?.toString() ?? generateLocalId(serverId: serverId),
      id: serverId,
      studentNumber: map['studentNumber']?.toString() ?? '',
      fullName: map['fullName']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      department: map['department']?.toString() ?? 'IT',
      level: (map['level'] as num?)?.toInt() ?? 4,
      gpa: (map['gpa'] as num?)?.toDouble() ?? 0.0,
      isActive: map['isActive'] as bool? ?? true,
      createdAt:
          DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      syncStatus: SyncStatus.fromName(map['syncStatus']?.toString()),
    );
  }

  Map<String, dynamic> toLocalMap() => {
        'localId': localId,
        'id': id,
        'studentNumber': studentNumber.trim(),
        'fullName': fullName.trim(),
        'email': email.trim(),
        'department': department.trim(),
        'level': level,
        'gpa': gpa,
        'isActive': isActive,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'syncStatus': syncStatus.name,
      };

  Map<String, dynamic> toCreateJson() => {
        'studentNumber': studentNumber.trim(),
        'fullName': fullName.trim(),
        'email': email.trim(),
        'department': department.trim(),
        'level': level,
        'gpa': gpa,
      };

  Map<String, dynamic> toUpdateJson() => {
        ...toCreateJson(),
        'isActive': isActive,
      };
}
