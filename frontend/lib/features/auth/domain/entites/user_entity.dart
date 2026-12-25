class UserEntity {
  final String id;
  final String fullName;
  final String username;
  final String email;
  final String? profileImage;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.username,
    required this.email,
    this.profileImage,
  });
}
