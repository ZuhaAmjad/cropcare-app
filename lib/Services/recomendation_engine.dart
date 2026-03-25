// lib/services/recommendation_engine.dart

import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:intl/intl.dart';
import 'package:cropcare_app/Services/weather.dart';

// ====================== MODELS ======================

class ScheduleItem {
  final String title;
  final String description;
  final String quantity;
  final String timing;
  final IconData icon;
  final Color color;
  final String? extraInfo;

  ScheduleItem({
    required this.title,
    required this.description,
    required this.quantity,
    required this.timing,
    required this.icon,
    required this.color,
    this.extraInfo,
  });
}

class SeasonRecommendation {
  final String title;
  final String description;
  final IconData icon;

  SeasonRecommendation(this.title, this.description, this.icon);
}

// ====================== RULE ENGINE (ALL 12 CROPS) ======================
class RecommendationEngine {
  static final Map<String, Map<String, dynamic>> _cropRules = {
    "Wheat": {
      "totalDays": 120,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 800,
          "n": 25,
          "p": 40,
          "k": 20,
        },
        {
          "name": "Tillering",
          "start": 16,
          "end": 40,
          "irrigation": 1200,
          "n": 60,
          "p": 20,
          "k": 20,
        },
        {
          "name": "Booting",
          "start": 41,
          "end": 75,
          "irrigation": 1000,
          "n": 40,
          "p": 0,
          "k": 20,
        },
        {
          "name": "Grain Filling",
          "start": 76,
          "end": 120,
          "irrigation": 800,
          "n": 30,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Aphid", "Hessian Fly", "Wheat Stem Sawfly"],
      },
      "pesticide": {
        "Aphid": "Imidacloprid 200 SL or Neem oil - 0.5 L/acre",
        "Hessian Fly": "Chlorpyrifos 20 EC - 1 L/acre",
      },
    },
    "Rice": {
      "totalDays": 110,
      "stages": [
        {
          "name": "Nursery",
          "start": 0,
          "end": 25,
          "irrigation": 1500,
          "n": 30,
          "p": 20,
          "k": 10,
        },
        {
          "name": "Tillering",
          "start": 26,
          "end": 50,
          "irrigation": 1800,
          "n": 60,
          "p": 20,
          "k": 20,
        },
        {
          "name": "Panicle Initiation",
          "start": 51,
          "end": 75,
          "irrigation": 1200,
          "n": 40,
          "p": 10,
          "k": 20,
        },
        {
          "name": "Grain Filling",
          "start": 76,
          "end": 110,
          "irrigation": 800,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Kharif": ["Stem Borer", "Leaf Folder", "Brown Planthopper"],
      },
      "pesticide": {
        "Stem Borer": "Cartap Hydrochloride or Chlorantraniliprole - 1 kg/acre",
      },
    },
    "Sugarcane": {
      "totalDays": 300,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 45,
          "irrigation": 2000,
          "n": 80,
          "p": 40,
          "k": 60,
        },
        {
          "name": "Tillering",
          "start": 46,
          "end": 120,
          "irrigation": 2500,
          "n": 120,
          "p": 30,
          "k": 40,
        },
        {
          "name": "Grand Growth",
          "start": 121,
          "end": 240,
          "irrigation": 1800,
          "n": 80,
          "p": 20,
          "k": 30,
        },
        {
          "name": "Maturity",
          "start": 241,
          "end": 300,
          "irrigation": 1000,
          "n": 20,
          "p": 10,
          "k": 20,
        },
      ],
      "pests": {
        "Kharif": ["Borers", "White Grub"],
      },
      "pesticide": {"Borers": "Chlorantraniliprole 18.5 SC - 0.3 L/acre"},
    },

    // ==================== PART 2 ====================
    "Maize": {
      "totalDays": 95,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 700,
          "n": 30,
          "p": 30,
          "k": 20,
        },
        {
          "name": "Vegetative",
          "start": 16,
          "end": 45,
          "irrigation": 1100,
          "n": 80,
          "p": 20,
          "k": 20,
        },
        {
          "name": "Tasseling",
          "start": 46,
          "end": 70,
          "irrigation": 900,
          "n": 40,
          "p": 0,
          "k": 20,
        },
        {
          "name": "Grain Filling",
          "start": 71,
          "end": 95,
          "irrigation": 700,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Kharif": ["Fall Armyworm", "Stem Borer"],
      },
      "pesticide": {"Fall Armyworm": "Emamectin Benzoate 5% SG - 0.2 kg/acre"},
    },
    "Cotton": {
      "totalDays": 180,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 30,
          "irrigation": 600,
          "n": 40,
          "p": 30,
          "k": 30,
        },
        {
          "name": "Squaring",
          "start": 31,
          "end": 70,
          "irrigation": 900,
          "n": 60,
          "p": 20,
          "k": 20,
        },
        {
          "name": "Flowering-Boll",
          "start": 71,
          "end": 140,
          "irrigation": 800,
          "n": 40,
          "p": 10,
          "k": 20,
        },
        {
          "name": "Maturity",
          "start": 141,
          "end": 180,
          "irrigation": 500,
          "n": 0,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Kharif": ["Pink Bollworm", "Whitefly", "Jassid"],
      },
      "pesticide": {
        "Pink Bollworm": "Chlorantraniliprole or Spinosad - 0.25 L/acre",
      },
    },
    "Barley": {
      "totalDays": 110,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 700,
          "n": 20,
          "p": 30,
          "k": 15,
        },
        {
          "name": "Tillering",
          "start": 16,
          "end": 40,
          "irrigation": 1000,
          "n": 50,
          "p": 20,
          "k": 15,
        },
        {
          "name": "Heading",
          "start": 41,
          "end": 80,
          "irrigation": 800,
          "n": 30,
          "p": 0,
          "k": 15,
        },
        {
          "name": "Grain Filling",
          "start": 81,
          "end": 110,
          "irrigation": 600,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Aphid", "Army Cutworm"],
      },
      "pesticide": {"Aphid": "Imidacloprid 200 SL - 0.5 L/acre"},
    },

    // ==================== PART 3 ====================
    "Mustard": {
      "totalDays": 95,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 600,
          "n": 20,
          "p": 30,
          "k": 15,
        },
        {
          "name": "Vegetative",
          "start": 16,
          "end": 40,
          "irrigation": 900,
          "n": 40,
          "p": 20,
          "k": 15,
        },
        {
          "name": "Flowering",
          "start": 41,
          "end": 70,
          "irrigation": 700,
          "n": 30,
          "p": 0,
          "k": 15,
        },
        {
          "name": "Pod Filling",
          "start": 71,
          "end": 95,
          "irrigation": 500,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Aphid", "Painted Bug"],
      },
      "pesticide": {"Aphid": "Imidacloprid or Neem oil - 0.5 L/acre"},
    },
    "Gram": {
      "totalDays": 100,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 500,
          "n": 15,
          "p": 40,
          "k": 20,
        },
        {
          "name": "Vegetative",
          "start": 16,
          "end": 40,
          "irrigation": 800,
          "n": 30,
          "p": 20,
          "k": 15,
        },
        {
          "name": "Flowering",
          "start": 41,
          "end": 70,
          "irrigation": 600,
          "n": 25,
          "p": 0,
          "k": 15,
        },
        {
          "name": "Pod Filling",
          "start": 71,
          "end": 100,
          "irrigation": 400,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Gram Pod Borer", "Aphid"],
      },
      "pesticide": {"Gram Pod Borer": "Chlorantraniliprole - 0.2 L/acre"},
    },
    "Lentil": {
      "totalDays": 95,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 500,
          "n": 15,
          "p": 35,
          "k": 15,
        },
        {
          "name": "Vegetative",
          "start": 16,
          "end": 40,
          "irrigation": 700,
          "n": 25,
          "p": 20,
          "k": 15,
        },
        {
          "name": "Flowering",
          "start": 41,
          "end": 70,
          "irrigation": 600,
          "n": 20,
          "p": 0,
          "k": 15,
        },
        {
          "name": "Pod Filling",
          "start": 71,
          "end": 95,
          "irrigation": 400,
          "n": 15,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Aphid", "Pod Borer"],
      },
      "pesticide": {"Aphid": "Imidacloprid - 0.4 L/acre"},
    },

    // ==================== PART 4 ====================
    "Bajra": {
      "totalDays": 85,
      "stages": [
        {
          "name": "Germination",
          "start": 0,
          "end": 15,
          "irrigation": 500,
          "n": 25,
          "p": 20,
          "k": 15,
        },
        {
          "name": "Vegetative",
          "start": 16,
          "end": 40,
          "irrigation": 800,
          "n": 40,
          "p": 15,
          "k": 15,
        },
        {
          "name": "Heading",
          "start": 41,
          "end": 65,
          "irrigation": 600,
          "n": 25,
          "p": 0,
          "k": 15,
        },
        {
          "name": "Grain Filling",
          "start": 66,
          "end": 85,
          "irrigation": 400,
          "n": 15,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Kharif": ["Shoot Fly", "Stem Borer"],
      },
      "pesticide": {"Shoot Fly": "Carbofuran or Imidacloprid - 0.5 L/acre"},
    },
    "Potato": {
      "totalDays": 90,
      "stages": [
        {
          "name": "Sprouting",
          "start": 0,
          "end": 20,
          "irrigation": 600,
          "n": 40,
          "p": 50,
          "k": 60,
        },
        {
          "name": "Vegetative",
          "start": 21,
          "end": 45,
          "irrigation": 900,
          "n": 60,
          "p": 20,
          "k": 30,
        },
        {
          "name": "Tuber Initiation",
          "start": 46,
          "end": 70,
          "irrigation": 800,
          "n": 30,
          "p": 0,
          "k": 30,
        },
        {
          "name": "Tuber Bulking",
          "start": 71,
          "end": 90,
          "irrigation": 700,
          "n": 20,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Rabi": ["Potato Tuber Moth", "Aphid"],
      },
      "pesticide": {"Tuber Moth": "Chlorpyrifos or Spinosad - 1 L/acre"},
    },
    "Tomato": {
      "totalDays": 120,
      "stages": [
        {
          "name": "Nursery",
          "start": 0,
          "end": 25,
          "irrigation": 500,
          "n": 30,
          "p": 30,
          "k": 20,
        },
        {
          "name": "Vegetative",
          "start": 26,
          "end": 50,
          "irrigation": 800,
          "n": 60,
          "p": 20,
          "k": 20,
        },
        {
          "name": "Flowering",
          "start": 51,
          "end": 80,
          "irrigation": 700,
          "n": 40,
          "p": 10,
          "k": 20,
        },
        {
          "name": "Fruiting",
          "start": 81,
          "end": 120,
          "irrigation": 600,
          "n": 30,
          "p": 0,
          "k": 0,
        },
      ],
      "pests": {
        "Kharif": ["Fruit Borer", "Whitefly"],
      },
      "pesticide": {
        "Fruit Borer": "Emamectin Benzoate or Spinosad - 0.2 kg/acre",
      },
    },
  };

  // ====================== MAIN METHOD (exact UI output) ======================
  // ====================== MAIN METHOD (Uses Real Weather Data) ======================
  static List<ScheduleItem> getFullSchedule({
    required String cropName,
    required double acres,
    required DateTime sowingDate,
    required WeatherModel weather, // ← Your current WeatherModel
  }) {
    final rules = _cropRules[cropName] ?? _cropRules["Wheat"]!;
    final daysSinceSowing = DateTime.now()
        .difference(sowingDate)
        .inDays
        .clamp(0, 400);

    final List<ScheduleItem> tasks = [];

    // Find current stage
    final stages = List<Map<String, dynamic>>.from(rules["stages"] as List);
    final currentStage = stages.firstWhere(
      (s) => daysSinceSowing >= s["start"] && daysSinceSowing <= s["end"],
      orElse: () => stages.last,
    );

    // ==================== REAL WEATHER CHECKS ====================
    final bool heavyRainForecast = weather.forecastRain
        .take(3)
        .any((r) => r > 8);
    final bool rainForecast =
        weather.forecastRain.take(2).any((r) => r > 5) ||
        weather.rainProbability > 8;
    final bool highTemperature = weather.tempC > 35;

    // 1. IRRIGATION + Weather Logic (Your original style)
    bool skipWater = heavyRainForecast || weather.rainProbability > 10;

    if (skipWater) {
      tasks.add(
        ScheduleItem(
          title: "Irrigation Check",
          description: "Monitor moisture levels",
          quantity: "Skip watering",
          timing: "Tomorrow",
          icon: Icons.water_drop,
          color: Colors.blue,
          extraInfo: "Rain forecast – postponed",
        ),
      );
    } else {
      final liters = (currentStage["irrigation"] * acres).round();
      tasks.add(
        ScheduleItem(
          title: "Irrigation Required",
          description: "Water $cropName field",
          quantity: "$liters liters/acre",
          timing: "Tomorrow",
          icon: Icons.water_drop,
          color: Colors.blue,
        ),
      );
    }

    // 2. FERTILIZER (Your original + temperature awareness)
    if (currentStage["n"] > 0) {
      tasks.add(
        ScheduleItem(
          title: "Nitrogen Application",
          description: "Apply Urea",
          quantity: "${(currentStage["n"] * acres / 2).round()} kg/acre",
          timing: "In 4 days",
          icon: Icons.grass,
          color: Colors.green,
          extraInfo: rainForecast
              ? "Postponed due to rain forecast"
              : highTemperature
              ? "Apply in evening - High temperature"
              : null,
        ),
      );
    }
    if (currentStage["p"] > 0) {
      tasks.add(
        ScheduleItem(
          title: "Phosphorus Application",
          description: "Apply DAP",
          quantity: "${(currentStage["p"] * acres).round()} kg/acre",
          timing: "In 6 days",
          icon: Icons.science,
          color: Colors.orange,
        ),
      );
    }

    // 3. PESTICIDE (Your original logic kept)
    final season = _getSeason(sowingDate);
    final pestsMap = Map<String, dynamic>.from(rules["pests"] ?? {});
    final pestList = List<String>.from(pestsMap[season] ?? []);
    final pest = pestList.isNotEmpty ? pestList[0] : "Aphid";
    final pesticideMap = Map<String, dynamic>.from(rules["pesticide"] ?? {});
    final pesticideQty = pesticideMap[pest] ?? "Neem oil - 10 kg/acre";

    tasks.add(
      ScheduleItem(
        title: "$pest Prevention",
        description: "Apply recommended pesticide",
        quantity: pesticideQty,
        timing: "In 8 days",
        icon: Icons.bug_report,
        color: Colors.deepOrange,
        extraInfo: highTemperature
            ? "High temperature may increase pest activity"
            : null,
      ),
    );

    // Optional: Add Heat Stress Alert if temperature is very high
    if (highTemperature) {
      tasks.add(
        ScheduleItem(
          title: "Heat Stress Protection",
          description: "Protect crop from high temperature",
          quantity: "Critical",
          timing: "Immediate",
          icon: Icons.wb_sunny,
          color: Colors.red,
          extraInfo: "Temperature: ${weather.tempC.toStringAsFixed(1)}°C",
        ),
      );
    }

    return tasks;
  }

  static String _getSeason(DateTime sowing) {
    final month = sowing.month;
    return (month >= 11 || month <= 3) ? "Rabi" : "Kharif";
  }

  // ====================== SEASON RECOMMENDATIONS (Bottom Cards) ======================
  static List<SeasonRecommendation> getSeasonRecommendations(String cropName) {
    return [
      SeasonRecommendation(
        "Pest Control",
        "Monitor for aphids - peak season in your region",
        Icons.bug_report,
      ),
      SeasonRecommendation(
        "Watering",
        "Reduce watering frequency as rainy season starts",
        Icons.water_drop,
      ),
      SeasonRecommendation(
        "Fertilization",
        "Increase nitrogen in spring growth stage",
        Icons.grass,
      ),
    ];
  }
}

// ignore: unused_element
Widget _buildSeasonCard(SeasonRecommendation rec) {
  return Container(
    width: 160,
    margin: const EdgeInsets.only(right: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
        // ignore: deprecated_member_use
        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Season Recommendations",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Icon(rec.icon, color: const Color(0xFF228B22), size: 28),
        const SizedBox(height: 10),
        Text(rec.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(
          rec.description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
      ],
    ),
  );
}
