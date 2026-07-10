class TariffModel {
  final String tariffType; // 'Domestic', 'Commercial', 'Industrial'
  final List<TariffSlab> slabs; // Slabs if domestic
  final double flatRate; // Flat rate for commercial/industrial

  TariffModel({
    required this.tariffType,
    required this.slabs,
    required this.flatRate,
  });

  factory TariffModel.fromJson(Map<String, dynamic> json) {
    var slabsList = json['slabs'] as List? ?? [];
    List<TariffSlab> slabs = slabsList.map((i) => TariffSlab.fromJson(i)).toList();
    return TariffModel(
      tariffType: json['tariffType'] ?? 'Domestic',
      slabs: slabs,
      flatRate: (json['flatRate'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'tariffType': tariffType,
        'slabs': slabs.map((e) => e.toJson()).toList(),
        'flatRate': flatRate,
      };

  // Default fallback TNEB 2024 Domestic Slabs (Tier 1 and Tier 2)
  static TariffModel getDefaultDomestic() {
    return TariffModel(
      tariffType: 'Domestic',
      flatRate: 0.0,
      slabs: [
        // Domestic has a special calculation logic based on total units <= 500 or > 500
        // We will represent individual slabs here
        TariffSlab(minUnits: 0, maxUnits: 100, rate: 0.0, tier: 1),
        TariffSlab(minUnits: 101, maxUnits: 200, rate: 2.35, tier: 1),
        TariffSlab(minUnits: 201, maxUnits: 400, rate: 4.70, tier: 1),
        TariffSlab(minUnits: 401, maxUnits: 500, rate: 6.30, tier: 1),
        // Tier 2 (> 500 units)
        TariffSlab(minUnits: 0, maxUnits: 100, rate: 0.0, tier: 2),
        TariffSlab(minUnits: 101, maxUnits: 400, rate: 4.70, tier: 2),
        TariffSlab(minUnits: 401, maxUnits: 500, rate: 6.30, tier: 2),
        TariffSlab(minUnits: 501, maxUnits: 600, rate: 8.40, tier: 2),
        TariffSlab(minUnits: 601, maxUnits: 800, rate: 9.45, tier: 2),
        TariffSlab(minUnits: 801, maxUnits: 1000, rate: 10.50, tier: 2),
        TariffSlab(minUnits: 1001, maxUnits: 999999, rate: 11.55, tier: 2),
      ],
    );
  }

  static TariffModel getDefaultCommercial() {
    return TariffModel(
      tariffType: 'Commercial',
      slabs: [],
      flatRate: 8.50,
    );
  }

  static TariffModel getDefaultIndustrial() {
    return TariffModel(
      tariffType: 'Industrial',
      slabs: [],
      flatRate: 7.50,
    );
  }
}

class TariffSlab {
  final int minUnits;
  final int maxUnits;
  final double rate;
  final int tier; // 1 for <=500, 2 for >500

  TariffSlab({
    required this.minUnits,
    required this.maxUnits,
    required this.rate,
    required this.tier,
  });

  factory TariffSlab.fromJson(Map<String, dynamic> json) {
    return TariffSlab(
      minUnits: json['minUnits'] ?? 0,
      maxUnits: json['maxUnits'] ?? 999999,
      rate: (json['rate'] ?? 0.0).toDouble(),
      tier: json['tier'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'minUnits': minUnits,
        'maxUnits': maxUnits,
        'rate': rate,
        'tier': tier,
      };
}
