import 'package:material_ui/material_ui.dart';
import '../service/reading_progress_service.dart';
import '../main.dart';

class ReadingStreak extends StatefulWidget{
  final ReadingProgressService _service;
  final int _totalPagesRead;
  const ReadingStreak({super.key, required this._service, required this._totalPagesRead});

  @override
  State<ReadingStreak> createState() => _ReadingStreakState();
}
class _ReadingStreakState extends State<ReadingStreak> {
  int getCurrentStreak() {
    return widget._service.getCurrentStreak();
  }

  int getHighestStreak() {
    return widget._service.getLongestStreak();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              left: -30,
              bottom: -50,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.14),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department_rounded,
                              size: 15,
                              color: Color(0xFFFFB26B),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'READING STREAK',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${widget._totalPagesRead} pages read',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _StreakMetric(
                          label: 'Current Streak',
                          value: '${getCurrentStreak()}',
                          unit: getCurrentStreak() == 1 ? 'day' : 'days',
                          icon: Icons.local_fire_department_rounded,
                          iconColor: const Color(0xFFFFA952),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 44,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: _StreakMetric(
                          label: 'Highest Streak',
                          value: '${getHighestStreak()}',
                          unit: getHighestStreak() == 1 ? 'day' : 'days',
                          icon: Icons.emoji_events_rounded,
                          iconColor: const Color(0xFFF6D365),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),  
    );
  }
}

// Style for Reading Streak
class _StreakMetric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color iconColor;

  const _StreakMetric({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 6),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -1,
                height: 1,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              unit,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}