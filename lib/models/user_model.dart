class UserModel {
  String id;
  String userType;
  String name;
  String email;
  String password;
  String address;
  String area;
  String city;
  String state;
  String status;
  String fcmId;

  UserModel({
    this.id = '',
    this.userType = '',
    this.name = '',
    this.email = '',
    this.password = '',
    this.address = '',
    this.area = '',
    this.city = '',
    this.state = '',
    this.status = '',
    this.fcmId = '',
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      userType: json['userType'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      address: json['address'] ?? '',
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
      status: json['status'] ?? '',
      fcmId: json['fcmId'] ?? '',
    );
  }
}
