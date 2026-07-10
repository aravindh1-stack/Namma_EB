class ApplianceModel {
  final String name;
  final String description; // e.g. 'Hours / day'
  final double kwRating; // Kilowatt usage
  int hoursPerDay;

  ApplianceModel({
    required this.name,
    required this.description,
    required this.kwRating,
    required this.hoursPerDay,
  });

  double calculateUnitsForBillingCycle(int days) {
    return kwRating * hoursPerDay * days;
  }

  // Fallback defaults matching Page 4 of the spec:
  // AC (1.5 Ton) -> 4 hrs -> 192 units
  // Fridge (300 L) -> 3 hrs -> 18 units
  // Water Heater -> 5 hrs -> 60 units
  // LED TV -> 7 hrs -> 18 units
  // Total: 288 units, Cost: Rs. 648.6
  static List<ApplianceModel> getDefaultAppliances() {
    return [
      ApplianceModel(
        name: 'AC (1.5 Ton)',
        description: 'Hours / day',
        kwRating: 0.8,
        hoursPerDay: 4,
      ),
      ApplianceModel(
        name: 'Fridge (300 L)',
        description: 'Hours / day',
        kwRating: 0.1,
        hoursPerDay: 3,
      ),
      ApplianceModel(
        name: 'Water Heater',
        description: 'Hours / day',
        kwRating: 0.2,
        hoursPerDay: 5,
      ),
      ApplianceModel(
        name: 'LED TV',
        description: 'Hours / day',
        kwRating: 0.043,
        hoursPerDay: 7,
      ),
    ];
  }
}
