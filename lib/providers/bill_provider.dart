import 'package:flutter/material.dart';
import '../models/bill_model.dart';
import '../models/tariff_model.dart';
import '../services/firebase_service.dart';
import '../utils/tariff_calculator.dart';

class BillProvider with ChangeNotifier {
  List<BillModel> _bills = [];
  bool _isLoading = false;
  TariffModel? _domesticTariff;
  TariffModel? _commercialTariff;
  TariffModel? _industrialTariff;

  List<BillModel> get bills => _bills;
  bool get isLoading => _isLoading;

  Future<void> loadTariffs() async {
    _domesticTariff = await FirebaseService.getTariff('Domestic');
    _commercialTariff = await FirebaseService.getTariff('Commercial');
    _industrialTariff = await FirebaseService.getTariff('Industrial');
    notifyListeners();
  }

  Future<void> loadBillHistory(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      _bills = await FirebaseService.getBillHistory(userId);
    } catch (e) {
      // Handle error or fallback
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<BillModel> calculateAndSaveBill({
    required String userId,
    required double units,
    required String tariffType,
    required String connectionName,
    String? serviceNumber,
  }) async {
    if (_domesticTariff == null) {
      await loadTariffs();
    }

    TariffModel tariffConfig;
    if (tariffType == 'Commercial') {
      tariffConfig = _commercialTariff ?? TariffModel.getDefaultCommercial();
    } else if (tariffType == 'Industrial') {
      tariffConfig = _industrialTariff ?? TariffModel.getDefaultIndustrial();
    } else {
      tariffConfig = _domesticTariff ?? TariffModel.getDefaultDomestic();
    }

    final calcResult = TariffCalculator.calculate(
      units: units,
      tariffType: tariffType,
      tariffConfig: tariffConfig,
    );

    final newBill = BillModel(
      id: 'bill_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      units: units.toInt(),
      tariffType: tariffType,
      billAmount: calcResult.amount,
      dateTime: DateTime.now(),
      connectionName: connectionName,
      serviceNumber: serviceNumber,
      breakDownLines: calcResult.breakdown,
    );

    _bills.insert(0, newBill);
    await FirebaseService.saveBill(newBill);
    notifyListeners();

    return newBill;
  }

  Future<void> deleteBill(String billId) async {
    _bills.removeWhere((element) => element.id == billId);
    await FirebaseService.deleteBill(billId);
    notifyListeners();
  }
}
