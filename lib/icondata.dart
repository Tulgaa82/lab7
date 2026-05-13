// ============================================================
// Цаг агаарын icon → IconData хөрвүүлэгч
// ============================================================
import 'package:flutter/material.dart';

IconData getWeatherIcon(String iconCode) {
  switch (iconCode) {
    case '01d': return Icons.wb_sunny;
    case '01n': return Icons.nights_stay;
    case '02d': return Icons.wb_cloudy;
    case '02n': return Icons.cloud;
    case '03d':
    case '03n': return Icons.cloud;
    case '04d':
    case '04n': return Icons.cloud_queue;
    case '09d':
    case '09n': return Icons.grain;
    case '10d': return Icons.wb_cloudy;
    case '10n': return Icons.cloud;
    case '11d':
    case '11n': return Icons.thunderstorm;
    case '13d':
    case '13n': return Icons.ac_unit;
    case '50d':
    case '50n': return Icons.foggy;
    default:    return Icons.wb_sunny;
  }
}

// ============================================================
// Цаг агаарын icon кодоос дэвсгэр өнгө тодорхойлох
// ============================================================
List<Color> getGradientColors(String iconCode) {
  switch (iconCode) {
    case '01d': return [const Color(0xFFFFC107), const Color(0xFFFF8F00)];
    case '01n': return [const Color(0xFF3949AB), const Color(0xFF1A237E)];
    case '02d':
    case '10d': return [const Color(0xFF29B6F6), const Color(0xFF0288D1)];
    case '02n':
    case '10n': return [const Color(0xFF5C6BC0), const Color(0xFF283593)];
    case '03d':
    case '03n':
    case '04d':
    case '04n': return [const Color(0xFF78909C), const Color(0xFF37474F)];
    case '09d':
    case '09n': return [const Color(0xFF42A5F5), const Color(0xFF1565C0)];
    case '11d':
    case '11n': return [const Color(0xFF616161), const Color(0xFF212121)];
    case '13d':
    case '13n': return [const Color(0xFF80DEEA), const Color(0xFF00ACC1)];
    case '50d':
    case '50n': return [const Color(0xFFB0BEC5), const Color(0xFF78909C)];
    default:    return [const Color(0xFF29B6F6), const Color(0xFF0288D1)];
  }
}