import 'package:shared_preferences/shared_preferences.dart';

/// A simple data class to hold the essential user information
/// that we want to persist in the app's session.
class AppUser {
  final int id;
  final String name;
  final String email;

  AppUser({required this.id, required this.name, required this.email});
}

/// This is the central service for managing the user's authentication state.
/// It uses the Singleton pattern to ensure there's only one instance in the app.
/// It is responsible for:
/// - Storing the current user's data in memory.
/// - Persisting the user's session to the device's local storage.
/// - Providing a single source of truth for the app's initial route.
class AuthService {
  // Private constructor to prevent direct instantiation.
  AuthService._();

  // The single, static instance of the service.
  static final AuthService instance = AuthService._();

  // --- State Variables ---

  // Holds the current user's data in memory for fast access. Can be null.
  AppUser? _currentUser;

  // Holds the user's profile completion status in memory.
  bool isProfileComplete = false;

  // The instance of SharedPreferences for persistent storage. 'late' is used
  // because it will be initialized in the async `init()` method.
  late SharedPreferences _prefs;

  // --- Public Getters ---

  /// A safe, public getter to access the current user's data.
  /// Returns `null` if no user is logged in, preventing crashes.
  AppUser? get currentUser => _currentUser;

  /// A simple boolean getter to quickly check if a user is logged in.
  bool get isLoggedIn => _currentUser != null;

  /// A centralized getter that determines the correct starting page for the app.
  /// This is the single source of truth for your app's initial navigation logic.
  String get initialRoute {
    if (isLoggedIn) {
      // If the user is logged in, we then check if their profile is complete.
      return isProfileComplete ? '/home' : '/initial-form';
    } else {
      // If the user is not logged in, they must go to the login page.
      return '/login';
    }
  }

  // --- Core Methods ---

  /// Initializes the service. This MUST be called at app startup (in your main.dart)
  /// to load any saved user session from the device's storage.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Check if a user ID exists in storage. This is our main indicator of a saved session.
    final userId = _prefs.getInt('userId');
    if (userId != null) {
      // If a session exists, load all user data into the in-memory state variables.
      final userName = _prefs.getString('userName') ?? '';
      final userEmail = _prefs.getString('userEmail') ?? '';
      _currentUser = AppUser(id: userId, name: userName, email: userEmail);

      // Also load the profile completion status.
      isProfileComplete = _prefs.getBool('isProfileComplete') ?? false;

      print('AuthService: Restored session for ${currentUser!.name}. Profile complete: $isProfileComplete');
    } else {
      print('AuthService: No saved session found.');
    }
  }

  /// This method is called from your LoginPage after a successful API login.
  /// It stores the user's data in memory and saves it to persistent storage.
  Future<void> login(int userId, String userName, String userEmail, {bool profileStatus = false}) async {
    // 1. Set the user for the current session.
    _currentUser = AppUser(id: userId, name: userName, email: userEmail);
    isProfileComplete = profileStatus;

    // 2. Save the user data to the device's persistent storage.
    await _prefs.setInt('userId', userId);
    await _prefs.setString('userName', userName);
    await _prefs.setString('userEmail', userEmail);
    await _prefs.setBool('isProfileComplete', isProfileComplete);

    print('AuthService: User logged in. Profile complete: $isProfileComplete');
  }

  /// This method should be called from your InitialFormPage after the user
  /// successfully saves their profile details to your backend.
  Future<void> markProfileAsComplete() async {
    if (isLoggedIn) {
      isProfileComplete = true;
      await _prefs.setBool('isProfileComplete', true);
      print('AuthService: User profile marked as complete.');
    }
  }

  /// This method is called from your logout button.
  /// It clears the user's data from memory and persistent storage.
  Future<void> logout() async {
    // 1. Clear the user from the current session.
    _currentUser = null;
    isProfileComplete = false;

    // 2. Remove all user data from persistent storage.
    await _prefs.clear();

    print('AuthService: User logged out and session cleared.');
  }
}