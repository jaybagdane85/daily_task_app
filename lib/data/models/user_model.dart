class UserModel {
  final String id,
      fullName,
      username,
      passwordHash,
      passwordSalt,
      recoveryPinHash,
      recoveryPinSalt,
      createdAt;
  final String? email;
  UserModel({
    required this.id,
    required this.fullName,
    required this.username,
    this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.recoveryPinHash,
    required this.recoveryPinSalt,
    required this.createdAt,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'username': username,
    'email': email,
    'passwordHash': passwordHash,
    'passwordSalt': passwordSalt,
    'recoveryPinHash': recoveryPinHash,
    'recoveryPinSalt': recoveryPinSalt,
    'createdAt': createdAt,
  };
  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'],
    fullName: j['fullName'] as String? ?? '',
    username: j['username'] as String? ?? '',
    email: j['email'] as String?,
    passwordHash: j['passwordHash'] as String? ?? '',
    passwordSalt: j['passwordSalt'] as String? ?? '',
    recoveryPinHash: j['recoveryPinHash'] as String? ?? '',
    recoveryPinSalt: j['recoveryPinSalt'] as String? ?? '',
    createdAt: j['createdAt'] as String? ?? '',
  );
}
