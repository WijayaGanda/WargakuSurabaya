import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class DetailSectionWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isStatus;
  final Color? statusColor;
  final bool isContent;

  const DetailSectionWidget({
    super.key,
    required this.label,
    required this.value,
    this.isStatus = false,
    this.statusColor,
    this.isContent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
          bottom: 12), // Kurangi dari 20 ke 12 untuk lebih rapat
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.black,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4), // Kurangi dari 8 ke 4 untuk lebih rapat
          if (isStatus)
            _buildStatusContainer()
          else if (isContent)
            _buildContentContainer()
          else
            _buildRegularContainer(),
        ],
      ),
    );
  }

  Widget _buildStatusContainer() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (statusColor ?? AppTheme.grey).withValues(alpha: 0.1),
            (statusColor ?? AppTheme.grey).withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor ?? AppTheme.grey,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (statusColor ?? AppTheme.grey).withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: statusColor ?? AppTheme.grey,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: statusColor ?? AppTheme.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentContainer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightGrey.withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          color: AppTheme.darkGrey,
          height: 1.6,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildRegularContainer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        value,
        style: const TextStyle(
          fontSize: 13,
          color: AppTheme.grey,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
      ),
    );
  }
}
