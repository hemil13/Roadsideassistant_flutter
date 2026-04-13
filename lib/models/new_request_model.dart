class NewRequestModel {
  String id;
  String name;
  String email;
  String address;
  String area;
  String city;
  String state;

  NewRequestModel({
    this.id = '',
    this.name = '',
    this.email = '',
    this.address = '',
    this.area = '',
    this.city = '',
    this.state = '',
  });

  factory NewRequestModel.fromJson(Map<String, dynamic> json) {
    return NewRequestModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      address: json['address'] ?? '',
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
    );
  }
}
