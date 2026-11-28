import 'package:flutter/material.dart';

class C {
  static bool dark = false;
  static Color get bg => dark ? const Color(0xFF101418) : const Color(0xFFF3F4F2);
  static Color get panel => dark ? const Color(0xFF1B2229) : Colors.white;
  static Color get ink => dark ? const Color(0xFFE7EDF3) : const Color(0xFF1B2430);
  static Color get mute => dark ? const Color(0xFF9AA7B4) : const Color(0xFF6B7683);
  static Color get line => dark ? const Color(0xFF303B45) : const Color(0xFFDFE3E7);
  static Color get grid => dark ? const Color(0xFF34414D) : const Color(0xFFE3E6EA);
  static const acc = Color(0xFFE4572E);
  static const ok = Color(0xFF2F9B68);
  static const blue = Color(0xFF5799DC);
  static const warn = Color(0xFFB7791F);
}

double? numOf(dynamic v) => v is num ? v.toDouble() : null;

String fmtNum(dynamic v) {
  if (v is num) {
    if (v.isFinite && v == v.roundToDouble()) return v.toInt().toString();
    return v.toString();
  }
  return '${v ?? ''}';
}

enum Phase { off, idle, rec, land, search }

const Map<Phase, List<String>> phaseText = {
  Phase.idle: ['Ожидание', 'Готов к записи'],
  Phase.rec: ['Запись', 'Идёт запись траектории'],
  Phase.land: ['Приземлился', 'Траектория готова'],
  Phase.search: ['Поиск', 'Режим поиска устройства'],
  Phase.off: ['Ожидание', 'Нет подключения к устройству'],
};

Color phaseColor(Phase p) {
  switch (p) {
    case Phase.rec:
      return C.acc;
    case Phase.land:
      return C.ok;
    case Phase.search:
      return C.blue;
    default:
      return C.mute;
  }
}

class MetricDef {
  final String key, label, unit;
  final int digits;
  const MetricDef(this.key, this.label, this.unit, this.digits);
}

const metricDefs = [
  MetricDef('alt', 'Высота', 'м', 1),
  MetricDef('vel', 'Скорость снижения', 'м/с', 1),
  MetricDef('ws', 'Ветер', 'м/с', 1),
  MetricDef('wd', 'Направление ветра', '°', 0),
  MetricDef('t', 'Температура', '°C', 1),
  MetricDef('h', 'Влажность', '%', 0),
  MetricDef('p', 'Давление', 'гПа', 1),
  MetricDef('mf', 'Магнитное поле', 'мкТ', 1),
  MetricDef('sat', 'Спутники', '', 0),
];

const dirNames = [
  'север',
  'северо-восток',
  'восток',
  'юго-восток',
  'юг',
  'юго-запад',
  'запад',
  'северо-запад'
];

/// Одна точка траектории.
class TPoint {
  final double timestamp;
  final double altitude, velocity, windSpeed, windDirection, windX, windY;
  final double? temperature, humidity, pressure, magneticField;
  final double ax, ay, az, roll, pitch, yaw;
  final int status;
  double t = 0, dx = 0, dy = 0;

  TPoint({
    required this.timestamp,
    required this.altitude,
    required this.velocity,
    required this.windSpeed,
    required this.windDirection,
    required this.windX,
    required this.windY,
    required this.temperature,
    required this.humidity,
    required this.pressure,
    required this.magneticField,
    required this.ax,
    required this.ay,
    required this.az,
    required this.roll,
    required this.pitch,
    required this.yaw,
    required this.status,
  });

  factory TPoint.fromMap(Map m) {
    double g(String k) => numOf(m[k]) ?? 0;
    return TPoint(
      timestamp: numOf(m['timestamp']) ??
          DateTime.now().millisecondsSinceEpoch.toDouble(),
      altitude: g('altitude'),
      velocity: g('velocity'),
      windSpeed: g('wind_speed'),
      windDirection: g('wind_direction'),
      windX: g('wind_speed_x'),
      windY: g('wind_speed_y'),
      temperature: numOf(m['temperature']),
      humidity: numOf(m['humidity']),
      pressure: numOf(m['pressure']),
      magneticField: numOf(m['magnetic_field']),
      ax: g('ax'),
      ay: g('ay'),
      az: g('az'),
      roll: g('roll'),
      pitch: g('pitch'),
      yaw: g('yaw'),
      status: (numOf(m['status']) ?? 0).toInt(),
    );
  }
}

class WindRow {
  final String start, end, samples;
  final double speed, dir;
  WindRow(this.start, this.end, this.speed, this.dir, this.samples);

  factory WindRow.fromMap(Map m) => WindRow(
        fmtNum(m['altitude_start']),
        fmtNum(m['altitude_end']),
        numOf(m['speed_avg']) ?? 0,
        numOf(m['direction_avg']) ?? 0,
        fmtNum(m['samples']),
      );

  Map<String, dynamic> toJson() => {
        'altitude_start': start,
        'altitude_end': end,
        'speed_avg': speed,
        'direction_avg': dir,
        'samples': samples,
      };
}

class LogEntry {
  final DateTime time;
  final String msg, type;
  LogEntry(this.time, this.msg, this.type);
}
