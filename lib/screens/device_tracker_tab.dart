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
      body: Column(
        children: [
          // Dark Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.headerGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(36),
                bottomRight: Radius.circular(36),
              ),
            ),
            padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.flash_on, color: Colors.white, size: 28),
                    const SizedBox(width: 8),
                    const Text('Namma ', style: TextStyle(fontSize: 22, color: Colors.white)),
                    const Text('EB', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('TN PowerCalc', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.6))),
              ],
            ),
          ),

          // Scrollable Appliance List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                const Text(
                  'Device Cost Tracker',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Find out which appliance is eating your electricity!\n(Per billing cycle - 60 Days)',
                  style: TextStyle(fontSize: 14, color: AppTheme.textLight, height: 1.4),
                ),
                const SizedBox(height: 20),

                // Cards list
                ...List.generate(_appliances.length, (index) {
                  final app = _appliances[index];
                  final appUnits = app.calculateUnitsForBillingCycle(_billingCycleDays);

                  IconData appIcon = Icons.ac_unit_rounded;
                  if (app.name.contains('Fridge')) {
                    appIcon = Icons.kitchen_rounded;
                  } else if (app.name.contains('Heater')) {
                    appIcon = Icons.water_drop_rounded;
                  } else if (app.name.contains('TV')) {
                    appIcon = Icons.tv_rounded;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.premiumShadow,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.inputBg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(appIcon, color: AppTheme.primaryNavy, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(app.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 16)),
                              const SizedBox(height: 4),
                              Text('${appUnits.toStringAsFixed(0)} Units est.', style: const TextStyle(fontSize: 12, color: AppTheme.textLight, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),

                        // Hours counter
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _decrementHours(index),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.remove, size: 16, color: AppTheme.textDark),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              child: Column(
                                children: [
                                  Text(
                                    app.hoursPerDay.toString().padLeft(2, '0'),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                                  ),
                                  const Text('hrs', style: TextStyle(fontSize: 10, color: AppTheme.textLight)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _incrementHours(index),
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey.shade300),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add, size: 16, color: AppTheme.textDark),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 20),

                // Total summary estimation box (matches screen exactly)
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TOTAL DEVICES ESTIMATE', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                              const SizedBox(height: 6),
                              Text('${totalUnits.toStringAsFixed(0)} Units', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('ESTIMATED COST', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                              const SizedBox(height: 6),
                              Text('₹ ${totalCost.toStringAsFixed(1)}', style: const TextStyle(color: AppTheme.orangePremium, fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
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
        ],
      ),
    );
  }
}
