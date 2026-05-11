class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Имэйл хаяг оруулна уу.';
    final regex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$');
    if (!regex.hasMatch(value.trim())) return 'Зөв имэйл хаяг оруулна уу.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Нууц үг оруулна уу.';
    if (value.length < 6) return 'Нууц үг хамгийн багадаа 6 тэмдэгт байх ёстой.';
    return null;
  }

  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) return 'Нууц үгийг давтан оруулна уу.';
    if (value != password) return 'Нууц үг таарахгүй байна.';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Нэр оруулна уу.';
    if (value.trim().length > 255) return 'Нэр хэт урт байна.';
    return null;
  }

  static String? title(String? value) {
    if (value == null || value.trim().isEmpty) return 'Гарчиг оруулна уу.';
    if (value.trim().length > 255) return 'Гарчиг хэт урт байна.';
    return null;
  }
}
