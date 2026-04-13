class HistoryModel {
  String id;
  String userId;
  String serviceProviderId;
  String name; // email from joined query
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

  HistoryModel({
    this.id = '',
    this.userId = '',
    this.serviceProviderId = '',
    this.name = '',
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

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      serviceProviderId: json['service_provider_id']?.toString() ?? '',
      name: json['email'] ?? '',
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
