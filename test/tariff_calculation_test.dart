import 'package:flutter_test/flutter_test.dart';
import 'package:namma_eb/models/tariff_model.dart';
import 'package:namma_eb/utils/tariff_calculator.dart';

void main() {
  group('TNEB Tariff Slabs Verification', () {
    late TariffModel domesticConfig;

    setUp(() {
      domesticConfig = TariffModel.getDefaultDomestic();
    });

    test('100 Units consumption should be completely free (Tier 1)', () {
      final result = TariffCalculator.calculate(
        units: 100,
        tariffType: 'Domestic',
        tariffConfig: domesticConfig,
      );
      expect(result.amount, 0.0);
    });

    test('200 Units consumption should cost Rs. 235.00 (Tier 1)', () {
      // 100 units free + 100 units * Rs. 2.35 = Rs. 235.00
      final result = TariffCalculator.calculate(
        units: 200,
        tariffType: 'Domestic',
        tariffConfig: domesticConfig,
      );
      expect(result.amount, 235.0);
    });

    test('288 Units consumption should cost Rs. 648.60 (Tier 1)', () {
      // 100 free + 100 * 2.35 + 88 * 4.70 = 235 + 413.6 = 648.6
      final result = TariffCalculator.calculate(
        units: 288,
        tariffType: 'Domestic',
        tariffConfig: domesticConfig,
      );
      expect(result.amount, 648.60);
    });

    test('600 Units consumption should cost Rs. 2880.00 (Tier 2)', () {
      // Tier 2 (>500 units):
      // 100 units free + 300 * 4.70 + 100 * 6.30 + 100 * 8.40
      // = 0 + 1410 + 630 + 840 = 2880.00
      final result = TariffCalculator.calculate(
        units: 600,
        tariffType: 'Domestic',
        tariffConfig: domesticConfig,
      );
      expect(result.amount, 2880.00);
    });

    test('Commercial Flat rate matches Rs. 8.50 per unit', () {
      final commConfig = TariffModel.getDefaultCommercial();
      final result = TariffCalculator.calculate(
        units: 100,
        tariffType: 'Commercial',
        tariffConfig: commConfig,
      );
      expect(result.amount, 850.0);
    });

    test('Industrial Flat rate matches Rs. 7.50 per unit', () {
      final indConfig = TariffModel.getDefaultIndustrial();
      final result = TariffCalculator.calculate(
        units: 100,
        tariffType: 'Industrial',
        tariffConfig: indConfig,
      );
      expect(result.amount, 750.0);
    });
  });
}
