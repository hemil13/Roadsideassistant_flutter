class VehicleModel {
  String id;
  String name; // regNo
  String type; // vehicleType
  String model; // vehicleModel
  String modelSP; // vehicleSubModel
  String color; // colour
  String year;
  String vin;

  VehicleModel({
    this.id = '',
    this.name = '',
    this.type = '',
    this.model = '',
    this.modelSP = '',
    this.color = '',
    this.year = '',
    this.vin = '',
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id']?.toString() ?? '',
      name: json['regNo'] ?? '',
      type: json['vehicleType'] ?? '',
      model: json['vehicleModel'] ?? '',
      modelSP: json['vehicleSubModel'] ?? '',
      color: json['colour'] ?? '',
      year: json['year'] ?? '',
      vin: json['vin'] ?? '',
    );
  }
}
