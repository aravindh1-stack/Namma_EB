import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';
import '../providers/bill_provider.dart';

class CalculatorTab extends StatefulWidget {
  const CalculatorTab({super.key});

  @override
  State<CalculatorTab> createState() => _CalculatorTabState();
}

class _CalculatorTabState extends State<CalculatorTab> with SingleTickerProviderStateMixin {
  final _unitsController = TextEditingController();
  String _selectedTariff = 'Domestic';
  bool _showResult = false;
  double _calculatedAmount = 0.0;
  List<String> _breakdown = [];
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutQuad),
    );
  }

  @override
  void dispose() {
    _unitsController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _calculate() async {
    final unitsText = _unitsController.text.trim();
    if (unitsText.isEmpty) return;

    final double? units = double.tryParse(unitsText);
    if (units == null || units < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid unit consumption number'),
          backgroundColor: AppTheme.redDanger,
        ),
      );
      return;
    }

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final billProvider = Provider.of<BillProvider>(context, listen: false);
    final userId = auth.currentUser?.uid ?? 'guest_user';
    final activeConnection = auth.currentUser?.connections.first.name ?? 'Home(Main)';
    final serviceNum = auth.currentUser?.connections.first.serviceNumber;

    final bill = await billProvider.calculateAndSaveBill(
      userId: userId,
      units: units,
      tariffType: _selectedTariff,
      connectionName: activeConnection,
      serviceNumber: serviceNum,
    );

    setState(() {
      _calculatedAmount = bill.billAmount;
      _breakdown = bill.breakDownLines;
      _showResult = true;
    });

    _animationController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Dark Header Section
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppTheme.headerGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
              padding: EdgeInsets.fromLTRB(24, statusBarHeight + 20, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        height: 28,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Namma ',
                        style: TextStyle(fontSize: 22, color: Colors.white),
                      ),
                      const Text(
                        'EB',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const Spacer(),
                      if (_showResult)
                        IconButton(
                          icon: const Icon(Icons.reply_rounded, color: Colors.white, size: 28),
                          onPressed: () {
                            setState(() {
                              _showResult = false;
                              _unitsController.clear();
                            });
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'TN PowerCalc',
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.6), letterSpacing: 1.0),
                  ),
                  const SizedBox(height: 24),
                  // Rates Synced Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Rates Synced: Govt Tariff 2024',
                          style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Form Content Viewport
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppTheme.premiumShadow,
                    ),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bill Check',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                        ),
                        const SizedBox(height: 20),

                        // Tariff Selector
                        const Text('Tariff Type', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppTheme.inputBg,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedTariff,
                              isExpanded: true,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textLight),
                              items: ['Domestic', 'Commercial', 'Industrial'].map((String val) {
                                return DropdownMenuItem<String>(
                                  value: val,
                                  child: Text(val, style: const TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w500)),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    _selectedTariff = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Unit input field
                        const Text('Units Consumed', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _unitsController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                          decoration: const InputDecoration(
                            hintText: 'e.g. 375',
                            prefixIcon: Icon(Icons.speed_rounded, color: AppTheme.textLight),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Calculate button
                        ElevatedButton(
                          onPressed: _calculate,
                          child: const Text('Calculate the Bill'),
                        ),
                      ],
                    ),
                  ),

                  // Calculated Result Card
                  if (_showResult) ...[
                    const SizedBox(height: 20),
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _slideAnimation.value),
                          child: child,
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppTheme.greenCharge,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppTheme.premiumShadow,
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ENERGY CHARGE',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white70,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '₹ ${_calculatedAmount.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Watermark document icon
                            Opacity(
                              opacity: 0.25,
                              child: Icon(
                                Icons.receipt_outlined,
                                size: 60,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Slab breakdowns info box
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Calculation Details',
                            style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark, fontSize: 15),
                          ),
                          const SizedBox(height: 12),
                          ..._breakdown.map((line) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  line,
                                  style: TextStyle(
                                    fontSize: line.startsWith('•') ? 13 : 14,
                                    fontWeight: line.startsWith('•') ? FontWeight.normal : FontWeight.bold,
                                    color: line.startsWith('•') ? AppTheme.textLight : AppTheme.textDark,
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
