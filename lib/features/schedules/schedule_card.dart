import 'package:flutter/material.dart';

import '../../core/models/municipal_models.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/municipal_widgets.dart';

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key, required this.schedule, required this.onTap});

  final ServiceSchedule schedule;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.recycling_rounded,
                    color: AppColors.deepGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.zone.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        schedule.zone.locationLabel.isEmpty
                            ? schedule.shiftName
                            : schedule.zone.locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Divider(height: 1),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                InfoChip(
                  icon: Icons.schedule_rounded,
                  label:
                      '${apiTime(schedule.startsAt)} – ${apiTime(schedule.endsAt)}',
                ),
                InfoChip(
                  icon: Icons.local_shipping_outlined,
                  label: schedule.vehicleCode.isEmpty
                      ? schedule.vehicleName
                      : schedule.vehicleCode,
                ),
                InfoChip(
                  icon: Icons.groups_2_outlined,
                  label: '${schedule.crew.length + 1} integrantes',
                ),
              ],
            ),
            if (schedule.hasTrip || schedule.attendanceComplete) ...[
              const SizedBox(height: 13),
              Row(
                children: [
                  Icon(
                    schedule.hasTrip
                        ? Icons.navigation_rounded
                        : Icons.fact_check_rounded,
                    size: 16,
                    color: schedule.hasTrip ? AppColors.green : AppColors.amber,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    schedule.hasTrip
                        ? schedule.trip!.inProgress
                              ? 'Recorrido en curso'
                              : 'Recorrido finalizado'
                        : 'Asistencia completa',
                    style: TextStyle(
                      color: schedule.hasTrip
                          ? AppColors.green
                          : AppColors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
