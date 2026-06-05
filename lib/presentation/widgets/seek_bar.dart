import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class SeekBar extends StatefulWidget {
  final Duration position;
  final Duration duration;
  final ValueChanged<Duration>? onSeek;

  const SeekBar({
    super.key,
    required this.position,
    required this.duration,
    this.onSeek,
  });

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _draggingValue;

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = widget.duration.inMilliseconds.toDouble();
    final current = _draggingValue ??
        widget.position.inMilliseconds.toDouble().clamp(0, total);
    final progress = total > 0 ? current / total : 0.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: AppColors.accent,
            inactiveTrackColor: isDark
                ? AppColors.darkShadowLight.withValues(alpha: 0.6)
                : AppColors.lightShadowDark.withValues(alpha: 0.3),
            thumbColor: AppColors.accent,
            overlayColor: AppColors.accent.withValues(alpha: 0.15),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (v) => setState(() => _draggingValue = v * total),
            onChangeEnd: (v) {
              widget.onSeek?.call(
                Duration(milliseconds: (v * total).toInt()),
              );
              setState(() => _draggingValue = null);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _fmt(Duration(milliseconds: current.toInt())),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              Text(
                _fmt(widget.duration),
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
