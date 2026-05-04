import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  static Future<String?> getNome() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_nome');
  }

  static Future<String?> getEscavadeira() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_escavadeira');
  }
}
