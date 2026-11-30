import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/order.dart';

/// Visualisasi empat tahap status pesanan yang dipakai bersama oleh
/// halaman Status Pesanan (setelah checkout) dan Detail Pesanan (riwayat).
class StatusTracker extends StatelessWidget {
  const StatusTracker({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final statuses = OrderStatus.values;
    final currentIdx = statuses.indexOf(status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status Pengiriman', style: AppTextStyles.subjudul),
          const SizedBox(height: 16),
          Row(
            children: statuses.asMap().entries.map((entry) {
              final idx = entry.key;
              final tahap = entry.value;
              final isDone = idx <= currentIdx;
              final isCurrent = idx == currentIdx;
              final warna = isDone ? AppColors.success : AppColors.textTertiary;

              return Expanded(
                child: Row(
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: isDone ? warna : AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: warna, width: 2),
                          ),
                          child: isDone
                              ? const Icon(Icons.check,
                                  color: Colors.white, size: 16)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tahap.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isCurrent ? FontWeight.w700 : FontWeight.w400,
                            color: isDone
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    if (idx < statuses.length - 1)
                      Expanded(
                        child: Container(
                          height: 2,
                          margin: const EdgeInsets.only(bottom: 20),
                          color: idx < currentIdx
                              ? AppColors.success
                              : AppColors.border,
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
