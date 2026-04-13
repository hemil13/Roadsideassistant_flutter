class ForemanServiceModel {
  String id;
  String name;
  String charge;
  String address;
  String area;
  String city;
  String state;
  String distance;

  ForemanServiceModel({
    this.id = '',
    this.name = '',
    this.charge = '',
    this.address = '',
    this.area = '',
    this.city = '',
    this.state = '',
    this.distance = '0',
  });

  factory ForemanServiceModel.fromJson(Map<String, dynamic> json, String chargeKey) {
    return ForemanServiceModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      charge: json[chargeKey] ?? '',
      address: json['address'] ?? '',
      area: json['area'] ?? '',
      city: json['city'] ?? '',
      state: json['state'] ?? '',
    );
  }
}
