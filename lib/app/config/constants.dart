import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0B0B0F);
  static const surface = Color(0xFF13131A);
  static const card = Color(0xFF1A1A23);
  static const cardHi = Color(0xFF242430);
  static const border = Color(0x1AFFFFFF);
  static const red = Color(0xFFE5202E);
  static const redLight = Color(0xFFFF4D5A);
  static const redDark = Color(0xFF8E0F1A);
  static const gold = Color(0xFFFFB84D);
  static const green = Color(0xFF2ECC71);
  static const text = Color(0xFFF5F5F7);
  static const textDim = Color(0xFF9A9AA8);

  static const gradient = LinearGradient(
    colors: [redLight, redDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppConfig {
  static const appName = 'PitStop PK';

  /// AI chatbot (any OpenAI-compatible endpoint: OpenAI, Groq, OpenRouter, Together, ...).
  /// Pass at build time, never hard-code:
  /// flutter run --dart-define=AI_API_KEY=sk-... --dart-define=AI_MODEL=gpt-4o-mini
    static const aiApiKey = String.fromEnvironment('AI_API_KEY', defaultValue: '');
     static const aiBaseUrl =
       String.fromEnvironment('AI_BASE_URL', defaultValue: 'https://api.groq.com/openai/v1');
   static const aiModel = String.fromEnvironment('AI_MODEL', defaultValue: 'openai/gpt-oss-120b');

  /// SOS: alert providers inside this radius first.
  static const sosRadiusKm = 15.0;
  static const maxSosTargets = 5;
}

class AppDisclaimers {
  static const emergencyDisclaimer =
      'PitStop PK is a connector between you and independent service providers in Islamabad. '
      'We do not guarantee arrival time, availability or service quality. '
      'In a life-threatening emergency call Rescue 1122 first.';

  static const aiAssistantDisclaimer =
      'AI suggestions are informational only and not a technical diagnosis. '
      'Always have a certified mechanic inspect your car before repairs.';

  static const partsDisclaimer =
      'PitStop PK does not guarantee that a part is genuine or fits your car.';
}

