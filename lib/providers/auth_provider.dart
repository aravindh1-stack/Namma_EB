import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await FirebaseService.login(email, password);
      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await FirebaseService.signUp(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      _isLoading = false;
      notifyListeners();
      return _currentUser != null;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await FirebaseService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  Future<void> upgradeToPro() async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(isPro: true);
      await FirebaseService.updateUserProfile(_currentUser!);
      notifyListeners();
    }
  }

  Future<void> downgradeToFree() async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(isPro: false);
      await FirebaseService.updateUserProfile(_currentUser!);
      notifyListeners();
    }
  }

  Future<void> addConnection(String name, String serviceNumber) async {
    if (_currentUser != null) {
      List<ConnectionModel> updated = List.from(_currentUser!.connections);
      updated.add(ConnectionModel(
        id: 'conn_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        serviceNumber: serviceNumber,
      ));
      _currentUser = _currentUser!.copyWith(connections: updated);
      await FirebaseService.updateUserProfile(_currentUser!);
      notifyListeners();
    }
  }

  Future<void> deleteConnection(String id) async {
    if (_currentUser != null) {
      List<ConnectionModel> updated = List.from(_currentUser!.connections);
      updated.removeWhere((element) => element.id == id);
      _currentUser = _currentUser!.copyWith(connections: updated);
      await FirebaseService.updateUserProfile(_currentUser!);
      notifyListeners();
    }
  }
}
