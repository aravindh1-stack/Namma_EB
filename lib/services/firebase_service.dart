import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/bill_model.dart';
import '../models/tariff_model.dart';

class FirebaseService {
  static bool _useMock = true;

  static bool get isMockMode => _useMock;

  // Mock Database in memory / SharedPreferences fallback
  static UserModel? _mockCurrentUser;
  static final List<BillModel> _mockBills = [];
  static TariffModel? _mockDomesticTariff;
  static TariffModel? _mockCommercialTariff;
  static TariffModel? _mockIndustrialTariff;

  static Future<void> initialize() async {
    try {
      // Check if Firebase files exist or if we can run
      // In web/desktop or normal apps, Firebase.initializeApp() throws if files are missing.
      await Firebase.initializeApp();
      _useMock = false;
      if (kDebugMode) {
        print("Firebase initialized successfully. Real mode active.");
      }
    } catch (e) {
      _useMock = true;
      if (kDebugMode) {
        print("Firebase init failed or missing config. Switching to OFFLINE MOCK MODE. Details: $e");
      }
      await _loadMockData();
    }
  }

  static Future<void> _loadMockData() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('mock_user');
    if (userJson != null) {
      _mockCurrentUser = UserModel.fromJson(jsonDecode(userJson));
    } else {
      // Default mock user matching PDF
      _mockCurrentUser = UserModel(
        uid: 'mock_uid_123',
        name: 'Abhishekk J',
        email: 'abhishekk@nammaeb.com',
        phone: '+91 - XXXX- 375',
        isPro: false,
        language: 'English',
        reminderEnabled: true,
        reminderDay: 3,
        connections: [
          ConnectionModel(id: 'conn_1', name: 'Home(Main)', serviceNumber: '+91 - XXXX- 375'),
        ],
      );
      await _saveMockUserToPrefs();
    }

    final billsJson = prefs.getString('mock_bills');
    if (billsJson != null) {
      final List decoded = jsonDecode(billsJson);
      _mockBills.clear();
      _mockBills.addAll(decoded.map((e) => BillModel.fromJson(e)).toList());
    } else {
      // Pre-populate one history item
      _mockBills.add(BillModel(
        id: 'bill_mock_1',
        userId: _mockCurrentUser!.uid,
        units: 288,
        tariffType: 'Domestic',
        billAmount: 648.60,
        dateTime: DateTime.now().subtract(const Duration(days: 5)),
        connectionName: 'Home(Main)',
        serviceNumber: '+91 - XXXX- 375',
        breakDownLines: [
          'Domestic Tariff (Tier 1 - Total units: 288)',
          '• 100 units (0 - 99): Free (₹0.00)',
          '• 100 units (100 - 199) × ₹2.35: ₹235.00',
          '• 88 units (200 - 287) × ₹4.70: ₹413.60',
        ],
      ));
      await _saveMockBillsToPrefs();
    }

    _mockDomesticTariff = TariffModel.getDefaultDomestic();
    _mockCommercialTariff = TariffModel.getDefaultCommercial();
    _mockIndustrialTariff = TariffModel.getDefaultIndustrial();
  }

  static Future<void> _saveMockUserToPrefs() async {
    if (_mockCurrentUser != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('mock_user', jsonEncode(_mockCurrentUser!.toJson()));
    }
  }

  static Future<void> _saveMockBillsToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_bills', jsonEncode(_mockBills.map((e) => e.toJson()).toList()));
  }

  // --- AUTHENTICATION ---
  static Future<UserModel?> login(String email, String password) async {
    if (_useMock) {
      if (_mockCurrentUser == null) {
        await _loadMockData();
      }
      return _mockCurrentUser;
    } else {
      UserCredential cred = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      return await getUserProfile(cred.user!.uid);
    }
  }

  static Future<UserModel?> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (_useMock) {
      _mockCurrentUser = UserModel(
        uid: 'mock_uid_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        isPro: false,
        connections: [
          ConnectionModel(
            id: 'conn_1',
            name: 'Home(Main)',
            serviceNumber: phone,
          ),
        ],
      );
      await _saveMockUserToPrefs();
      return _mockCurrentUser;
    } else {
      UserCredential cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      UserModel user = UserModel(
        uid: cred.user!.uid,
        name: name,
        email: email,
        phone: phone,
        isPro: false,
        connections: [
          ConnectionModel(
            id: 'conn_1',
            name: 'Home(Main)',
            serviceNumber: phone,
          ),
        ],
      );
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(user.toJson());
      return user;
    }
  }

  static Future<void> signOut() async {
    if (!_useMock) {
      await FirebaseAuth.instance.signOut();
    }
  }

  // --- USER PROFILE ---
  static Future<UserModel?> getUserProfile(String uid) async {
    if (_useMock) {
      return _mockCurrentUser;
    } else {
      DocumentSnapshot doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserModel.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    }
  }

  static Future<void> updateUserProfile(UserModel user) async {
    if (_useMock) {
      _mockCurrentUser = user;
      await _saveMockUserToPrefs();
    } else {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set(user.toJson());
    }
  }

  // --- TARIFF CONFIGURATION ---
  static Future<TariffModel> getTariff(String tariffType) async {
    if (_useMock) {
      if (tariffType == 'Commercial') return _mockCommercialTariff!;
      if (tariffType == 'Industrial') return _mockIndustrialTariff!;
      return _mockDomesticTariff!;
    } else {
      DocumentSnapshot doc =
          await FirebaseFirestore.instance.collection('tariffs').doc(tariffType).get();
      if (doc.exists) {
        return TariffModel.fromJson(doc.data() as Map<String, dynamic>);
      } else {
        // Populate default if not found
        TariffModel defaultTariff = tariffType == 'Commercial'
            ? TariffModel.getDefaultCommercial()
            : (tariffType == 'Industrial'
                ? TariffModel.getDefaultIndustrial()
                : TariffModel.getDefaultDomestic());
        await FirebaseFirestore.instance
            .collection('tariffs')
            .doc(tariffType)
            .set(defaultTariff.toJson());
        return defaultTariff;
      }
    }
  }

  // Admin utility to edit/sync tariff from Firestore
  static Future<void> saveTariff(TariffModel tariff) async {
    if (_useMock) {
      if (tariff.tariffType == 'Commercial') _mockCommercialTariff = tariff;
      if (tariff.tariffType == 'Industrial') _mockIndustrialTariff = tariff;
      if (tariff.tariffType == 'Domestic') _mockDomesticTariff = tariff;
    } else {
      await FirebaseFirestore.instance
          .collection('tariffs')
          .doc(tariff.tariffType)
          .set(tariff.toJson());
    }
  }

  // --- BILL HISTORY ---
  static Future<List<BillModel>> getBillHistory(String userId) async {
    if (_useMock) {
      return _mockBills;
    } else {
      QuerySnapshot snap = await FirebaseFirestore.instance
          .collection('bill_history')
          .where('userId', isEqualTo: userId)
          .orderBy('dateTime', descending: true)
          .get();
      return snap.docs
          .map((doc) => BillModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    }
  }

  static Future<void> saveBill(BillModel bill) async {
    if (_useMock) {
      _mockBills.insert(0, bill);
      await _saveMockBillsToPrefs();
    } else {
      await FirebaseFirestore.instance
          .collection('bill_history')
          .doc(bill.id)
          .set(bill.toJson());
    }
  }

  static Future<void> deleteBill(String billId) async {
    if (_useMock) {
      _mockBills.removeWhere((element) => element.id == billId);
      await _saveMockBillsToPrefs();
    } else {
      await FirebaseFirestore.instance.collection('bill_history').doc(billId).delete();
    }
  }
}
