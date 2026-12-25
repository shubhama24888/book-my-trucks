class BmtProfileStore {
  static Future<void> saveGoogleProfile(
    String roleLabel, {
    String? name,
    String? email,
  }) async {
    final prefs = await sp.SharedPreferences.getInstance();
    if (name != null && name.trim().isNotEmpty) {
      await prefs.setString('bmt_user_name_$roleLabel', name.trim());
    }
    if (email != null && email.trim().isNotEmpty) {
      await prefs.setString('bmt_user_email_$roleLabel', email.trim());
    }
  }

  static Future> getProfile(String roleLabel) async {
    final prefs = await sp.SharedPreferences.getInstance();
    return {
      'name': prefs.getString('bmt_user_name_$roleLabel') ?? '',
      'email': prefs.getString('bmt_user_email_$roleLabel') ?? '',
    };
  }
}
