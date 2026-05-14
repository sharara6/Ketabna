import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Notifier that holds the current auth user, loading state, and onboarding status.
/// Used by GoRouter's refreshListenable so redirect runs when auth changes.
class AuthRefreshNotifier extends ChangeNotifier {
  User? _user;
  bool _isLoading = true;

  /// True = onboarding done (has genres + languages), false = not done, null = still loading user data.
  bool? _onboardingComplete;

  /// Route to open after sign-in (e.g. club invite while logged out).
  String? _pendingRoute;

  User? get currentUser => _user;
  bool get isLoading => _isLoading;
  bool? get isOnboardingComplete => _onboardingComplete;
  String? get pendingRoute => _pendingRoute;

  void setPendingRoute(String? route) {
    if (_pendingRoute == route) return;
    _pendingRoute = route;
    notifyListeners();
  }

  String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  void setUser(User? user) {
    if (_user == user) return;
    _user = user;
    _isLoading = false;
    if (user == null) _onboardingComplete = null;
    notifyListeners();
  }

  void setLoading() {
    _isLoading = true;
    notifyListeners();
  }

  /// Call when user profile data is loaded. Onboarding is complete when favoriteGenres and languages are non-empty.
  /// If userModel is null (user doc deleted from Firestore), forces logout by setting user to null.
  void setOnboardingComplete(bool complete) {
    if (_onboardingComplete == complete) return;
    _onboardingComplete = complete;
    notifyListeners();
  }

  /// Call when user document is deleted from Firestore (e.g., account deleted).
  /// This will trigger a logout by clearing the current user.
  void onUserDocumentDeleted() {
    setUser(null);
  }
}
