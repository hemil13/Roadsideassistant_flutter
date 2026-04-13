class NewForemanServiceModel {
  String id;
  String userId;
  String name;
  String fcmId;
  String regNo;
  String type;
  String model;
  String problemType;
  String problemSubType;
  String other;
  String latitude;
  String longitude;
  String address;
  String date;
  String status;
  String charge;

  NewForemanServiceModel({
    this.id = '',
    this.userId = '',
    this.name = '',
    this.fcmId = '',
    this.regNo = '',
    this.type = '',
    this.model = '',
    this.problemType = '',
    this.problemSubType = '',
    this.other = '',
    this.latitude = '',
    this.longitude = '',
    this.address = '',
    this.date = '',
    this.status = '',
    this.charge = '',
  });

  factory NewForemanServiceModel.fromJson(Map<String, dynamic> json) {
    return NewForemanServiceModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      name: json['name'] ?? '',
      fcmId: json['fcmId'] ?? '',
      regNo: json['regNo'] ?? '',
      type: json['type'] ?? '',
      model: json['model'] ?? '',
      problemType: json['problemType'] ?? '',
      problemSubType: json['problemSubType'] ?? '',
      other: json['other'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      address: json['address'] ?? '',
      date: json['created_date'] ?? '',
      status: json['status'] ?? '',
      charge: json['charge'] ?? '',
    );
  }
}
