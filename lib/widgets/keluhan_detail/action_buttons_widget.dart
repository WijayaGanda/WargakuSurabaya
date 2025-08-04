import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/keluhan_model.dart';
import '../../providers/keluhan_provider.dart';
import '../../providers/auth_provider.dart';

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
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Column(
          children: [
            // Delete button (only show if status is BELUM DITANGGAPI and user is owner)
            if (keluhanProvider.canDeleteKeluhan(
                keluhan.status, keluhan.userId, authProvider.uidMedcen)) ...[
              const SizedBox(height: 3),
              _buildDeleteButton(),
            ],

            // Complete button (only show if status is SUDAH DITINDAKLANJUTI AND user role is OPD/instansi)
            if (keluhanProvider.canCompleteKeluhan(keluhan.status) &&
                _isOpdRole(
                    authProvider.user?.role, authProvider.user?.roleId)) ...[
              const SizedBox(height: 3),
              _buildCompleteButton(),
            ],
          ],
        );
      },
    );
  }

  // Helper method to check if user role is OPD/instansi
  bool _isOpdRole(String? userRole, int? roleId) {
    if (userRole == null && roleId == null) return false;

    // Check by role ID first (more reliable)
    if (roleId != null) {
      final isOpdById = roleId == 9; // ID 9 = OPD

      // Debug logging
      debugPrint('🔍 ActionButtonsWidget - Complete button visibility check:');
      debugPrint('   - User role: $userRole');
      debugPrint('   - User role ID: $roleId');
      debugPrint('   - Is OPD by ID: $isOpdById');
      debugPrint('   - Keluhan status: ${keluhan.status}');
      debugPrint(
          '   - Can complete: ${keluhanProvider.canCompleteKeluhan(keluhan.status)}');
      debugPrint(
          '   - Show complete button: ${keluhanProvider.canCompleteKeluhan(keluhan.status) && isOpdById}');

      return isOpdById;
    }

    // Fallback to role name if role ID not available
    final role = userRole!.toLowerCase();
    final isOpdByName = role == 'opd' ||
        role == 'instansi' ||
        role == 'admin' ||
        role == 'dinas';

    // Debug logging
    debugPrint(
        '🔍 ActionButtonsWidget - Complete button visibility check (fallback):');
    debugPrint('   - User role: $userRole');
    debugPrint('   - Is OPD by name: $isOpdByName');
    debugPrint('   - Keluhan status: ${keluhan.status}');
    debugPrint(
        '   - Can complete: ${keluhanProvider.canCompleteKeluhan(keluhan.status)}');
    debugPrint(
        '   - Show complete button: ${keluhanProvider.canCompleteKeluhan(keluhan.status) && isOpdByName}');

    return isOpdByName;
  }

  Widget _buildDeleteButton() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(26, 0, 26, 26),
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
      margin: const EdgeInsets.fromLTRB(26, 0, 26, 26),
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
