import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static const String userProfilesTable = 'user_profiles';

  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;

  SupabaseService._internal();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  SupabaseClient get supabase => Supabase.instance.client;

  User? get currentUser => supabase.auth.currentUser;

  Session? get currentSession => supabase.auth.currentSession;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {"full_name": fullName},
      );

      final user = response.user;
      if (user == null) {
        throw Exception("User creation failed.");
      }

      try {
        await supabase.from(userProfilesTable).upsert({
          "id": user.id,
          "email": email,
          "full_name": fullName,
        });
      } catch (_) {
        // The database trigger creates this row. This fallback can be blocked
        // when email confirmation is enabled and no authenticated session exists.
      }

      return response;
    } catch (e) {
      throw Exception("Signup failed → $e");
    }
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      await ensureUserProfileExists();
      return response;
    } catch (e) {
      throw Exception("Login failed → $e");
    }
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final result = await supabase
          .from(userProfilesTable)
          .select()
          .eq("id", user.id)
          .maybeSingle();

      return result ?? _profileFromAuthUser(user);
    } catch (e) {
      if (_isMissingTableError(e)) {
        return _profileFromAuthUser(user);
      }
      throw Exception("Failed to fetch profile → $e");
    }
  }

  Future<void> updateUserProfile({
    required String fullName,
    String? phone,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("No logged in user.");

      final updates = <String, dynamic>{"full_name": fullName};
      if (phone != null) {
        updates["phone"] = phone;
      }

      await supabase.from(userProfilesTable).update(updates).eq("id", user.id);
    } catch (e) {
      if (_isMissingTableError(e)) {
        throw Exception(
          "Supabase table '$userProfilesTable' is missing. Run the SQL setup file first.",
        );
      }
      throw Exception("Profile update failed → $e");
    }
  }

  Future<void> updateRiskProfile({
    required int riskScore,
    required String riskProfile,
    Map<int, dynamic>? responses,
  }) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw Exception("No logged in user.");

      String? responseAt(int index) => responses?[index]?.toString();

      await supabase
          .from(userProfilesTable)
          .update({
            "risk_score": riskScore,
            "risk_profile": riskProfile,
            "age_group": responseAt(0),
            "monthly_income": responses?[1],
            "savings_range": responseAt(2),
            "investment_horizon": responseAt(3),
            "financial_goals": responses?[4] is List ? responses![4] : null,
            "risk_tolerance": responseAt(5),
            "investment_knowledge": responseAt(6),
            "investment_capacity": responseAt(7),
          })
          .eq("id", user.id);
    } catch (e) {
      if (_isMissingTableError(e)) {
        return;
      }
      throw Exception("Risk profile update failed → $e");
    }
  }

  Future<void> ensureUserProfileExists() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final profile = await supabase
          .from(userProfilesTable)
          .select()
          .eq("id", user.id)
          .maybeSingle();

      if (profile == null) {
        await supabase.from(userProfilesTable).insert({
          "id": user.id,
          "email": user.email,
          "full_name":
              user.userMetadata?["full_name"] ??
              user.email?.split("@").first ??
              "New User",
        });
      }
    } catch (e) {
      if (_isMissingTableError(e)) {
        return;
      }
      // Login should not fail if a profile repair is blocked by RLS/network.
    }
  }

  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      throw Exception("Logout failed → $e");
    }
  }

  Map<String, dynamic> _profileFromAuthUser(User user) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    return {
      "id": user.id,
      "email": user.email ?? "",
      "full_name":
          metadata["full_name"] ??
          user.email?.split("@").first ??
          "Capital Guide User",
      "phone": metadata["phone"] ?? "Not provided",
      "risk_profile": null,
      "risk_score": 0,
    };
  }

  bool _isMissingTableError(Object error) {
    if (error is PostgrestException) {
      return error.code == "PGRST205" ||
          error.message.contains("Could not find the table");
    }

    final message = error.toString();
    return message.contains("PGRST205") ||
        message.contains("Could not find the table") ||
        message.contains("public.$userProfilesTable");
  }
}
