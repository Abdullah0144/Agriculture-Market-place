/// User model for the application
class UserModel {
  final String id;
  final String email;
  final String name;
  final String role; // 'Farmer' or 'Customer'
  final String? profileImage;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      role: json['role']?.toString() ?? 'Customer',
      profileImage: json['profile_image_url']?.toString() ?? 
                    json['profileImage']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role,
      'profile_image_url': profileImage,
    };
  }
}









