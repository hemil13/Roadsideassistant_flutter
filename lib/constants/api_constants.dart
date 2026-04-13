class ApiConstants {
  static const String baseUrl = 'http://192.168.1.12/RoadSideAssistant/';

  // Auth
  static const String login = '${baseUrl}login.php';
  static const String signup = '${baseUrl}signup.php';
  static const String forgotPassword = '${baseUrl}forgotPassword.php';

  // Users
  static const String getUserList = '${baseUrl}getUsers.php';
  static const String deleteUser = '${baseUrl}deleteUser.php';

  // Vehicle
  static const String addVehicle = '${baseUrl}addVehicle.php';
  static const String updateVehicle = '${baseUrl}updateVehicle.php';
  static const String getVehicle = '${baseUrl}getVehicle.php';

  // Models
  static const String getModel = '${baseUrl}getModel.php';
  static const String getSubModel = '${baseUrl}getSubModel.php';
  static const String getYear = '${baseUrl}getYear.php';

  // Orders
  static const String addCase = '${baseUrl}addCase.php';
  static const String getHistory = '${baseUrl}getHistory.php';
  static const String getNewService = '${baseUrl}getNewService.php';
  static const String getForemanHistory = '${baseUrl}getForemanHistory.php';

  // Foreman
  static const String getForeman = '${baseUrl}getForeman.php';
  static const String getForemanList = '${baseUrl}getForemanList.php';
  static const String deleteForeman = '${baseUrl}deleteForeman.php';
  static const String getForemanLocation = '${baseUrl}getForemanLocation.php';
  static const String updateForemanStatus = '${baseUrl}updateForemanStatus.php';
  static const String updateForemanServiceStatus = '${baseUrl}updateForemanServiceStatus.php';

  // Charges
  static const String addCharge = '${baseUrl}addCharge.php';
  static const String getCharge = '${baseUrl}getCharge.php';

  // Location
  static const String addDriverLocation = '${baseUrl}addDriverLocation.php';

  // FCM
  static const String updateFcm = '${baseUrl}updateFcm.php';
}
