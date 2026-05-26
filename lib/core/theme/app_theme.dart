import 'package:flutter/material.dart';
import 'package:autotecapp/models/order.dart';

// Order status colors
const Color kReceivedColor = Color(0xFF2196F3);
const Color kWaitingColor = Color(0xFFFF9800);
const Color kStraighteningColor = Color(0xFF9C27B0);
const Color kPaintingColor = Color(0xFF00BCD4);
const Color kReadyColor = Color(0xFF4CAF50);
const Color kDeliveredColor = Color(0xFF757575);
const Color kCancelledColor = Color(0xFFF44336);

/// Returns the display color for the given order status
Color statusColor(OrderStatus status) {
  switch (status) {
    case OrderStatus.received:
      return kReceivedColor;
    case OrderStatus.waiting:
      return kWaitingColor;
    case OrderStatus.straightening:
      return kStraighteningColor;
    case OrderStatus.painting:
      return kPaintingColor;
    case OrderStatus.ready:
      return kReadyColor;
    case OrderStatus.delivered:
      return kDeliveredColor;
    case OrderStatus.cancelled:
      return kCancelledColor;
  }
}

/// Returns the icon for the given order status
IconData statusIcon(OrderStatus status) {
  switch (status) {
    case OrderStatus.received:
      return Icons.inbox;
    case OrderStatus.waiting:
      return Icons.pause_circle_outline;
    case OrderStatus.straightening:
      return Icons.build;
    case OrderStatus.painting:
      return Icons.format_paint;
    case OrderStatus.ready:
      return Icons.check_circle_outline;
    case OrderStatus.delivered:
      return Icons.done_all;
    case OrderStatus.cancelled:
      return Icons.cancel_outlined;
  }
}

/// Application theme configuration
class AppTheme {
  static ThemeData get theme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          primary: const Color(0xFF2196F3),
          secondary: const Color(0xFF03DAC6),
          error: const Color(0xFFB00020),
          surface: const Color(0xFFF5F5F5),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2196F3),
          foregroundColor: Colors.white,
          elevation: 2,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2196F3),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(fontSize: 14),
          bodySmall: TextStyle(fontSize: 12),
          labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      );
}
