
import 'dart:ui';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../backend/services/api_endpoint.dart';


extension NumberParsing on String {
  int parseInt() {
    return int.parse(this);
  }

  double parseDouble() {
    return double.parse(this);
  }
}
extension EndPointExtensions on String {
  String addBaseURl() {
    return ApiEndpoint.baseUrl + this;
  }

  double parseDouble() {
    return double.parse(this);
  }
}


class HexColor extends Color {
  static int _getColorFromHex(String hexColor) {
    hexColor = hexColor.toUpperCase().replaceAll("#", "");
    if (hexColor.length == 6) {
      hexColor = "FF$hexColor";
    }
    return int.parse(hexColor, radix: 16);
  }

  HexColor(final String hexColor) : super(_getColorFromHex(hexColor));
}

extension SupperRoute on String {
  Future? get toNamed => Get.toNamed(this);
  Future? get offAllNamed => Get.offAllNamed(this);
  Future? get offNamed => Get.offNamed(this);
}

extension DateTimeShow on DateTime{
  String get showFullDate => DateFormat('dd MMMM, yyyy').format(this);
  String get showDate => DateFormat('dd').format(this);
  String get showMonthFull => DateFormat.MMMM().format(this);
  String get showMonthSub => DateFormat('MMM').format(this);

  String get showMonthSubCapital => DateFormat('MMM').format(this).toUpperCase();
  String get showYearHalf => DateFormat('yy').format(this);
  String get showYearFull => DateFormat('yyyy').format(this);

  String get showWeek => DateFormat('EEEE').format(this);
  String get showTimeOnly => DateFormat('HH:mm:ss').format(this);
  String get showDateOnly => DateFormat('yyyy-MM-dd').format(this);
}



