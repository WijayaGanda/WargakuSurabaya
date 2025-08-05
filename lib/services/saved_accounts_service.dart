import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/saved_account_model.dart';

class SavedAccountsService {
  static const String _savedAccountsKey = 'saved_accounts';
  static const String _rememberedAccountKey =
      'remembered_account'; // Single remembered account
  static const int _maxSavedAccounts = 5; // Maximum number of accounts to save

  /// Get all saved accounts
  static Future<List<SavedAccount>> getSavedAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedAccountsJson = prefs.getStringList(_savedAccountsKey) ?? [];

      List<SavedAccount> accounts = savedAccountsJson
          .map((jsonString) {
            try {
              final Map<String, dynamic> accountMap = json.decode(jsonString);
              return SavedAccount.fromJson(accountMap);
            } catch (e) {
              debugPrint('❌ Error parsing saved account: $e');
              return null;
            }
          })
          .where((account) => account != null)
          .cast<SavedAccount>()
          .toList();

      // Sort by last login time (most recent first)
      accounts.sort((a, b) => b.lastLoginTime.compareTo(a.lastLoginTime));

      debugPrint('📖 Retrieved ${accounts.length} saved accounts');
      return accounts;
    } catch (e) {
      debugPrint('❌ Error getting saved accounts: $e');
      return [];
    }
  }

  /// Get the single remembered account (with password)
  static Future<SavedAccount?> getRememberedAccount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final accountJson = prefs.getString(_rememberedAccountKey);

      if (accountJson != null) {
        final accountData = json.decode(accountJson) as Map<String, dynamic>;
        return SavedAccount.fromJson(accountData);
      }

      return null;
    } catch (e) {
      debugPrint('❌ Error getting remembered account: $e');
      return null;
    }
  }

  /// Save or update an account
  /// New mechanism: Maksimal 1 remembered account, otomatis replace yang lama
  static Future<bool> saveAccount({
    required String username,
    required String displayName,
    String? avatarUrl,
    bool isRemembered = false,
    String? password, // Plain password parameter
  }) async {
    try {
      // Jika user centang "remember me", simpan sebagai remembered account
      if (isRemembered && password != null) {
        // Hapus remembered account yang lama (jika ada)
        await clearRememberedAccount();

        // Simpan sebagai remembered account baru
        final rememberedAccount = SavedAccount(
          username: username,
          displayName: displayName,
          avatarUrl: avatarUrl,
          lastLoginTime: DateTime.now(),
          isRemembered: true,
          plainPassword: password, // Simpan plain password
        );

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
            _rememberedAccountKey, json.encode(rememberedAccount.toJson()));

        debugPrint(
            '💾 Saved remembered account: $username (replaced old one if exists)');
        return true;
      }

      // Regular account saving (tanpa password, hanya untuk history)
      final allAccounts = await getSavedAccounts();

      // Remove existing account with same username if exists
      allAccounts.removeWhere((account) => account.username == username);

      // Add new account at the beginning
      final newAccount = SavedAccount(
        username: username,
        displayName: displayName,
        avatarUrl: avatarUrl,
        lastLoginTime: DateTime.now(),
        isRemembered: isRemembered,
      );

      allAccounts.insert(0, newAccount);

      // Keep only maximum number of accounts
      if (allAccounts.length > _maxSavedAccounts) {
        allAccounts.removeRange(_maxSavedAccounts, allAccounts.length);
      }

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final accountsJson =
          allAccounts.map((account) => json.encode(account.toJson())).toList();
      await prefs.setStringList(_savedAccountsKey, accountsJson);

      debugPrint('💾 Saved account: $username (remembered: $isRemembered)');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving account: $e');
      return false;
    }
  }

  /// Get plain password for remembered account
  static Future<String?> getRememberedPassword(String username) async {
    try {
      final rememberedAccount = await getRememberedAccount();
      if (rememberedAccount != null &&
          rememberedAccount.username == username &&
          rememberedAccount.plainPassword != null) {
        return rememberedAccount
            .plainPassword; // Return plain password directly
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error getting remembered password: $e');
      return null;
    }
  }

  /// Clear remembered account (the one with password)
  static Future<bool> clearRememberedAccount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_rememberedAccountKey);
      debugPrint('🧹 Cleared remembered account');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing remembered account: $e');
      return false;
    }
  }

  /// Clean up duplicates and ensure only one remembered account exists
  /// Call this on app startup to fix any storage inconsistencies
  static Future<void> cleanupRememberedAccounts() async {
    try {
      debugPrint('🧹 Starting cleanup of remembered accounts...');

      // Get current remembered account
      final rememberedAccount = await getRememberedAccount();

      // Get all saved accounts
      final savedAccounts = await getSavedAccounts();

      // Remove any duplicates from saved accounts list that match remembered account
      if (rememberedAccount != null) {
        savedAccounts.removeWhere((account) =>
            account.username == rememberedAccount.username &&
            account.isRemembered);

        // Save cleaned up list
        final prefs = await SharedPreferences.getInstance();
        final accountsJson = savedAccounts
            .map((account) => json.encode(account.toJson()))
            .toList();
        await prefs.setStringList(_savedAccountsKey, accountsJson);

        debugPrint(
            '🧹 Removed ${savedAccounts.length} duplicate remembered accounts from saved list');
      }

      debugPrint('🧹 Cleanup completed');
    } catch (e) {
      debugPrint('❌ Error during cleanup: $e');
    }
  }

  /// Remove a specific account
  static Future<bool> removeAccount(String username) async {
    try {
      final accounts = await getSavedAccounts();
      accounts.removeWhere((account) => account.username == username);

      final prefs = await SharedPreferences.getInstance();
      final accountsJson =
          accounts.map((account) => json.encode(account.toJson())).toList();
      await prefs.setStringList(_savedAccountsKey, accountsJson);

      debugPrint('🗑️ Removed account: $username');
      return true;
    } catch (e) {
      debugPrint('❌ Error removing account: $e');
      return false;
    }
  }

  /// Update remember status for an account
  static Future<bool> updateRememberStatus(
      String username, bool isRemembered) async {
    try {
      final accounts = await getSavedAccounts();
      final accountIndex =
          accounts.indexWhere((account) => account.username == username);

      if (accountIndex != -1) {
        accounts[accountIndex] = SavedAccount(
          username: accounts[accountIndex].username,
          displayName: accounts[accountIndex].displayName,
          avatarUrl: accounts[accountIndex].avatarUrl,
          lastLoginTime: accounts[accountIndex].lastLoginTime,
          isRemembered: isRemembered,
        );

        final prefs = await SharedPreferences.getInstance();
        final accountsJson =
            accounts.map((account) => json.encode(account.toJson())).toList();
        await prefs.setStringList(_savedAccountsKey, accountsJson);

        debugPrint('🔄 Updated remember status for $username: $isRemembered');
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('❌ Error updating remember status: $e');
      return false;
    }
  }

  /// Get remembered accounts only
  static Future<List<SavedAccount>> getRememberedAccounts() async {
    try {
      final accounts = await getSavedAccounts();
      return accounts.where((account) => account.isRemembered).toList();
    } catch (e) {
      debugPrint('❌ Error getting remembered accounts: $e');
      return [];
    }
  }

  /// Check if user has any remembered accounts
  static Future<bool> hasRememberedAccounts() async {
    try {
      final rememberedAccounts = await getRememberedAccounts();
      return rememberedAccounts.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Clear all saved accounts
  static Future<bool> clearAllAccounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_savedAccountsKey);
      debugPrint('🧹 Cleared all saved accounts');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing saved accounts: $e');
      return false;
    }
  }

  /// Clear only non-remembered accounts
  static Future<bool> clearNonRememberedAccounts() async {
    try {
      final accounts = await getSavedAccounts();
      final rememberedAccounts =
          accounts.where((account) => account.isRemembered).toList();

      final prefs = await SharedPreferences.getInstance();
      final accountsJson = rememberedAccounts
          .map((account) => json.encode(account.toJson()))
          .toList();
      await prefs.setStringList(_savedAccountsKey, accountsJson);

      debugPrint('🧹 Cleared non-remembered accounts');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing non-remembered accounts: $e');
      return false;
    }
  }

  /// Get account by username
  static Future<SavedAccount?> getAccountByUsername(String username) async {
    try {
      final accounts = await getSavedAccounts();
      final accountIndex =
          accounts.indexWhere((account) => account.username == username);
      return accountIndex != -1 ? accounts[accountIndex] : null;
    } catch (e) {
      debugPrint('❌ Error getting account by username: $e');
      return null;
    }
  }
}
