import 'package:flutter/material.dart';

import '../../../models/weather_models.dart';
import '../../../widgets/empty_data_card.dart';

class TemperatureChart extends StatelessWidget {
  final List<ForecastItem> items;
  final String unit;

  const TemperatureChart({
    super.key,
    required this.items,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme
        .of(context)
        .colorScheme;

    if (items.isEmpty) {
      return const EmptyDataCard(
        message: 'Chưa có dữ liệu để hiển thị biểu đồ.',
      );
    }

    final sortedItems = [...items]
      ..sort(
            (a, b) => a.forecastTime.compareTo(b.forecastTime),
      );

    final sampleCount = sortedItems.length < 6
        ? sortedItems.length
        : 6;

    final sampled = List<ForecastItem>.generate(
      sampleCount,
          (index) {
        if (sampleCount == 1) return sortedItems.first;

        final sourceIndex =
        (index * (sortedItems.length - 1) /
            (sampleCount - 1))
            .round();

        return sortedItems[sourceIndex];
      },
    );

    final values = sampled.map((item) {
      final temperature = item.predictedTemperature;

      return unit == '°F'
          ? temperature * 9 / 5 + 32
          : temperature;
    }).toList();

    final firstTime = sampled.first.forecastTime.toLocal();
    final firstValue = values.first;

    return Container(
      height: 195,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Biểu đồ nhiệt độ 24h',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              Text(
                '${firstTime.hour.toString().padLeft(2, '0')}:00'
                    '  ·  ${firstValue.toStringAsFixed(0)}$unit',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: CustomPaint(
              painter: _TemperatureLinePainter(
                values: values,
                times: sampled
                    .map((e) => e.forecastTime.toLocal())
                    .toList(),
                unit: unit,
                lineColor: colorScheme.primary,
                gridColor: colorScheme.outlineVariant,
                labelColor: colorScheme.onSurfaceVariant,
                centerColor: colorScheme.surfaceContainerLow,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemperatureLinePainter extends CustomPainter {
  final List<double> values;
  final List<DateTime> times;
  final String unit;

  final Color lineColor;
  final Color gridColor;
  final Color labelColor;
  final Color centerColor;

  _TemperatureLinePainter({
    required this.values,
    required this.times,
    required this.unit,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
    required this.centerColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const left = 25.0;
    const right = 8.0;
    const top = 8.0;
    const bottom = 25.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    if (chartWidth <= 0 || chartHeight <= 0) return;

    final minValue = values.reduce(
          (a, b) => a < b ? a : b,
    );

    final maxValue = values.reduce(
          (a, b) => a > b ? a : b,
    );

    final spread = maxValue - minValue;
    final padding = spread == 0 ? 2.0 : spread * 0.25;

    final lower = minValue - padding;
    final upper = maxValue + padding;

    double xAt(int index) {
      return left +
          (values.length == 1
              ? 0
              : index * chartWidth / (values.length - 1));
    }

    double yAt(double value) {
      return top +
          (upper - value) / (upper - lower) * chartHeight;
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final labelStyle = TextStyle(
      color: labelColor,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    // Đường lưới và nhãn nhiệt độ.
    for (var row = 0; row < 3; row++) {
      final y = top + row * chartHeight / 2;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final labelValue = upper - row * (upper - lower) / 2;

      final text = TextPainter(
        text: TextSpan(
          text: '${labelValue.toStringAsFixed(0)}°',
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )
        ..layout();

      text.paint(
        canvas,
        Offset(0, y - text.height / 2),
      );
    }

    // Tạo các điểm dữ liệu.
    final points = List<Offset>.generate(
      values.length,
          (index) =>
          Offset(
            xAt(index),
            yAt(values[index]),
          ),
    );

    // Vẽ đường biểu diễn nhiệt độ.
    final linePath = Path()
      ..moveTo(points.first.dx, points.first.dy);

    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // Vẽ các điểm dữ liệu.
    final pointPaint = Paint()
      ..color = lineColor;

    final centerPaint = Paint()
      ..color = centerColor;

    for (final point in points) {
      canvas.drawCircle(point, 4, pointPaint);
      canvas.drawCircle(point, 1.8, centerPaint);
    }

    // Chọn các mốc thời gian hiển thị.
    final labelIndexes = values.length <= 4
        ? List<int>.generate(values.length, (i) => i)
        : <int>[
      0,
      (values.length - 1) ~/ 3,
      (2 * (values.length - 1) / 3).round(),
      values.length - 1,
    ];

    final uniqueIndexes = labelIndexes.toSet().toList();

    for (final index in uniqueIndexes) {
      final hour =
          '${times[index].hour.toString().padLeft(2, '0')}h';

      final text = TextPainter(
        text: TextSpan(
          text: hour,
          style: labelStyle,
        ),
        textDirection: TextDirection.ltr,
      )
        ..layout();

      final x = (xAt(index) - text.width / 2).clamp(
        left - 3,
        size.width - right - text.width + 3,
      );

      text.paint(
        canvas,
        Offset(
          x.toDouble(),
          size.height - text.height - 1,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TemperatureLinePainter oldDelegate,) {
    if (oldDelegate.unit != unit ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.centerColor != centerColor) {
      return true;
    }

    if (oldDelegate.values.length != values.length ||
        oldDelegate.times.length != times.length) {
      return true;
    }

    for (var i = 0; i < values.length; i++) {
      if (oldDelegate.values[i] != values[i] ||
          oldDelegate.times[i] != times[i]) {
        return true;
      }
    }

    return false;
  }
}
