class UserModel {
  final int? id;
  final String username;
  final String email;
  final String fullName;

  UserModel({
    this.id,
    required this.username,
    required this.email,
    required this.fullName,
  });

  // Convert JSON to User object
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      fullName: json['fullName'],
    );
  }

  // Convert User object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'fullName': fullName,
    };
  }
}