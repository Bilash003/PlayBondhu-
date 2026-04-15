import "package:playbondhu/core/constants/app_constants.dart";

/// Bangladesh mobile in E.164: `+880` + national digits (no leading 0).
abstract final class BdPhone {
  static const prefix = "+880";

  /// Accepts `01XXXXXXXXX`, `1XXXXXXXXX`, or `8801...` and returns `+8801XXXXXXXXX`.
  static String? tryParseToE164(String raw) {
    final digits = raw.replaceAll(RegExp(r"\D"), "");
    if (digits.isEmpty) return null;

    String national;
    if (digits.startsWith("880") && digits.length >= 13) {
      national = digits.substring(3);
    } else if (digits.startsWith("0") && digits.length == 11) {
      national = digits.substring(1);
    } else if (digits.length == 10 && digits.startsWith("1")) {
      national = digits;
    } else {
      return null;
    }

    if (!_isValidNational(national)) return null;
    return "$prefix$national";
  }

  static bool _isValidNational(String national) {
    return RegExp(r"^1[3-9]\d{8}$").hasMatch(national);
  }

  static String? validateOrNull(String raw) {
    final e164 = tryParseToE164(raw);
    if (e164 == null) return null;
    return e164;
  }

  static String validationMessage() => AppStrings.validationPhoneInvalid;
}
