class UserModel {
  final int? userId;
  final String email;
  final String passwordHash;
  final String fullName;
  final String? phone;
  final String? avatarPath;
  final String role; // 'TRAVELER' | 'ADMIN'
  final String status; // 'ACTIVE' | 'BLOCKED'
  final String createdAt;
  final String updatedAt;
  final String userCode;
  final String title;
  final String memberTier;
  final int rewardPoints;
  final double walletBalance;
  final String subRole;

  const UserModel({
    this.userId,
    required this.email,
    required this.passwordHash,
    required this.fullName,
    this.phone,
    this.avatarPath,
    this.role = 'TRAVELER',
    this.status = 'ACTIVE',
    required this.createdAt,
    required this.updatedAt,
    this.userCode = '#VDK-001',
    this.title = 'Hội viên Lữ Hành',
    this.memberTier = 'VÀNG',
    this.rewardPoints = 0,
    this.walletBalance = 1500000,
    this.subRole = 'TRAVELER',
  });

  bool get isAdmin => role.toUpperCase() == 'ADMIN';
  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['UserID'] as int?,
      email: (map['Email'] ?? '') as String,
      passwordHash: (map['PasswordHash'] ?? '') as String,
      fullName: (map['FullName'] ?? '') as String,
      phone: map['Phone'] as String?,
      avatarPath: map['AvatarPath'] as String?,
      role: (map['Role'] ?? 'TRAVELER') as String,
      status: (map['Status'] ?? 'ACTIVE') as String,
      createdAt: (map['CreatedAt'] ?? '') as String,
      updatedAt: (map['UpdatedAt'] ?? '') as String,
      userCode: (map['UserCode'] ?? '#VDK-001') as String,
      title: (map['Title'] ?? 'Travel Blogger & Nhiếp ảnh gia') as String,
      memberTier: (map['MemberTier'] ?? 'VÀNG') as String,
      rewardPoints: (map['RewardPoints'] as num?)?.toInt() ?? 0,
      walletBalance: (map['WalletBalance'] as num?)?.toDouble() ?? 1500000.0,
      subRole: (map['SubRole'] ?? 'TRAVELER') as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (userId != null) 'UserID': userId,
      'Email': email,
      'PasswordHash': passwordHash,
      'FullName': fullName,
      'Phone': phone,
      'AvatarPath': avatarPath,
      'Role': role,
      'Status': status,
      'CreatedAt': createdAt,
      'UpdatedAt': updatedAt,
      'UserCode': userCode,
      'Title': title,
      'MemberTier': memberTier,
      'RewardPoints': rewardPoints,
      'WalletBalance': walletBalance,
      'SubRole': subRole,
    };
  }

  UserModel copyWith({
    int? userId,
    String? email,
    String? passwordHash,
    String? fullName,
    String? phone,
    String? avatarPath,
    String? role,
    String? status,
    String? createdAt,
    String? updatedAt,
    String? userCode,
    String? title,
    String? memberTier,
    int? rewardPoints,
    double? walletBalance,
    String? subRole,
  }) {
    return UserModel(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userCode: userCode ?? this.userCode,
      title: title ?? this.title,
      memberTier: memberTier ?? this.memberTier,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      walletBalance: walletBalance ?? this.walletBalance,
      subRole: subRole ?? this.subRole,
    );
  }
}
