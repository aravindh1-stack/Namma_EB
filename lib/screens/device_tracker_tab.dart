import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../models/appliance_model.dart';
import '../models/tariff_model.dart';
import '../utils/tariff_calculator.dart';

class DeviceTrackerTab extends StatefulWidget {
  const DeviceTrackerTab({super.key});

  @override
  State<DeviceTrackerTab> createState() => _DeviceTrackerTabState();
}

class _DeviceTrackerTabState extends State<DeviceTrackerTab> {
  final List<ApplianceModel> _appliances = ApplianceModel.getDefaultAppliances();
  final int _billingCycleDays = 60; // Standard bi-monthly billing

  double get _totalEstimatedUnits {
    double total = 0.0;
    for (var app in _appliances) {
      total += app.calculateUnitsForBillingCycle(_billingCycleDays);
    }
    return total;
  }

  double get _estimatedCost {
    
    // We run the calculator engine on the estimated units
    final calcResult = TariffCalculator.calculate(
      units: _totalEstimatedUnits,
      tariffType: 'Domestic',
      tariffConfig: TariffModel.getDefaultDomestic(),
    );
    return calcResult.amount;
  }

  void _incrementHours(int index) {
    if (_appliances[index].hoursPerDay < 24) {
      setState(() {
        _appliances[index].hoursPerDay += 1;
      });
    }
  }

  void _decrementHours(int index) {
    if (_appliances[index].hoursPerDay > 0) {
      setState(() {
        _appliances[index].hoursPerDay -= 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final totalUnits = _totalEstimatedUnits;
    final totalCost = _estimatedCost;

    return Scaffold(
      backgroundColor: AppTheme.primaryNavy,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.headerGradient,
        ),
        child: Column(
          children: [
            // Dark Header Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.flash_on_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Text(
                                'Namma ',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'EB',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'TN PowerCalc',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.6),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Rates Synced Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.greenCharge,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Rates Synced: Govt Tariff 2024',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // White Main Content Sheet
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                    children: [
                      const Text(
                        'Device Cost Tracker',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Find out which appliance is eating your electricity!\n(Per billing cycle - 60 Days)',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppTheme.textLight,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Appliance Items List
                      ...List.generate(_appliances.length, (index) {
                        final app = _appliances[index];

                        IconData appIcon = Icons.ac_unit_rounded;
                        Color iconColor = Colors.blue;
                        if (app.name.contains('Fridge')) {
                          appIcon = Icons.thermostat_rounded;
                          iconColor = Colors.indigoAccent;
                        } else if (app.name.contains('Heater')) {
                          appIcon = Icons.fireplace_rounded;
                          iconColor = Colors.redAccent;
                        } else if (app.name.contains('TV')) {
                          appIcon = Icons.tv_rounded;
                          iconColor = Colors.grey.shade700;
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Icon wrapper
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  appIcon,
                                  color: iconColor,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      app.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textDark,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Hours / day',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Controls
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => _decrementHours(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.remove,
                                        size: 14,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 38,
                                    alignment: Alignment.center,
                                    child: Text(
                                      app.hoursPerDay.toString().padLeft(2, '0'),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _incrementHours(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.add,
                                        size: 14,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 12),

                      // Dashed Divider
                      Row(
                        children: List.generate(40, (index) {
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              height: 1.5,
                              color: Colors.grey.shade300,
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 24),

                      // Bottom Dark Estimate Card
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TOTAL DEVICES ESTIMATE',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      totalUnits.toStringAsFixed(0),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Units',
                                      style: TextStyle(
                                        color: Colors.white60,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'COST',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '₹ ${totalCost.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
