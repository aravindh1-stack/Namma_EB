import '../models/tariff_model.dart';

class TariffCalculationResult {
  final double amount;
  final List<String> breakdown;

  TariffCalculationResult({
    required this.amount,
    required this.breakdown,
  });
}

class TariffCalculator {
  static TariffCalculationResult calculate({
    required double units,
    required String tariffType,
    required TariffModel tariffConfig,
  }) {
    if (units <= 0) {
      return TariffCalculationResult(amount: 0.0, breakdown: ['No consumption recorded.']);
    }

    if (tariffType == 'Commercial') {
      double rate = tariffConfig.flatRate > 0 ? tariffConfig.flatRate : 8.50;
      double total = units * rate;
      return TariffCalculationResult(
        amount: total,
        breakdown: [
          'Commercial Tariff Type',
          'Flat rate: ₹$rate per unit',
          'Total: $units units × ₹$rate = ₹${total.toStringAsFixed(2)}',
        ],
      );
    } else if (tariffType == 'Industrial') {
      double rate = tariffConfig.flatRate > 0 ? tariffConfig.flatRate : 7.50;
      double total = units * rate;
      return TariffCalculationResult(
        amount: total,
        breakdown: [
          'Industrial Tariff Type',
          'Flat rate: ₹$rate per unit',
          'Total: $units units × ₹$rate = ₹${total.toStringAsFixed(2)}',
        ],
      );
    } else {
      // Domestic
      int tier = units <= 500 ? 1 : 2;
      double totalAmount = 0.0;
      List<String> breakdown = [];
      breakdown.add('Domestic Tariff (Tier $tier - Total units: ${units.toStringAsFixed(0)})');

      // Filter slabs for active tier
      List<TariffSlab> activeSlabs =
          tariffConfig.slabs.where((slab) => slab.tier == tier).toList();

      if (activeSlabs.isEmpty) {
        // Fallback to defaults
        activeSlabs = TariffModel.getDefaultDomestic()
            .slabs
            .where((slab) => slab.tier == tier)
            .toList();
      }

      // Sort slabs by minUnits
      activeSlabs.sort((a, b) => a.minUnits.compareTo(b.minUnits));

      double remainingUnits = units;

      for (var slab in activeSlabs) {
        if (remainingUnits <= 0) break;

        double slabCapacity = (slab.minUnits == 0)
            ? slab.maxUnits.toDouble()
            : (slab.maxUnits - slab.minUnits + 1).toDouble();
        double unitsInSlab = remainingUnits > slabCapacity ? slabCapacity : remainingUnits;

        double slabCost = unitsInSlab * slab.rate;
        totalAmount += slabCost;
        remainingUnits -= unitsInSlab;

        if (unitsInSlab > 0) {
          int startRange = slab.minUnits;
          int endRange = (slab.minUnits == 0)
              ? unitsInSlab.toInt()
              : (slab.minUnits + unitsInSlab.toInt() - 1);
          String rangeText = '$startRange - $endRange';
          if (slab.rate == 0) {
            breakdown.add('• ${unitsInSlab.toInt()} units ($rangeText): Free (₹0.00)');
          } else {
            breakdown.add(
                '• ${unitsInSlab.toInt()} units ($rangeText) × ₹${slab.rate.toStringAsFixed(2)}: ₹${slabCost.toStringAsFixed(2)}');
          }
        }
      }

      return TariffCalculationResult(
        amount: totalAmount,
        breakdown: breakdown,
      );
    }
  }
}
