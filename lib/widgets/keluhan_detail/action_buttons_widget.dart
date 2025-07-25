import 'package:flutter/material.dart';
import '../../models/keluhan_model.dart';
import '../../providers/keluhan_provider.dart';

class ActionButtonsWidget extends StatelessWidget {
  final KeluhanModel keluhan;
  final KeluhanProvider keluhanProvider;
  final VoidCallback onDelete;
  final VoidCallback onComplete;

  const ActionButtonsWidget({
    super.key,
    required this.keluhan,
    required this.keluhanProvider,
    required this.onDelete,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Delete button (only show if status is BELUM DITANGGAPI)
        if (keluhanProvider.canDeleteKeluhan(keluhan.status)) ...[
          const SizedBox(height: 24),
          _buildDeleteButton(),
        ],

        // Complete button (only show if status is SUDAH DITINDAKLANJUTI)
        if (keluhanProvider.canCompleteKeluhan(keluhan.status)) ...[
          const SizedBox(height: 24),
          _buildCompleteButton(),
        ],
      ],
    );
  }

  Widget _buildDeleteButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: keluhanProvider.isDeletingKeluhan ? null : onDelete,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
        ),
        child: keluhanProvider.isDeletingKeluhan
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Hapus Keluhan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCompleteButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: keluhanProvider.isCompletingKeluhan ? null : onComplete,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
        ),
        child: keluhanProvider.isCompletingKeluhan
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Selesaikan Laporan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
