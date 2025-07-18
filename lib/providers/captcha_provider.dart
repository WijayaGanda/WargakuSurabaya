import 'package:flutter/foundation.dart';
import 'package:slider_captcha/slider_captcha.dart';

class CaptchaProvider with ChangeNotifier {
  final SliderController _sliderController = SliderController();
  bool _isLoading = false;
  String? _errorMessage;
  int _attemptCount = 0;
  static const int _maxAttempts = 5;

  // Getters
  SliderController get sliderController => _sliderController;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get attemptCount => _attemptCount;
  int get maxAttempts => _maxAttempts;
  int get remainingAttempts => _maxAttempts - _attemptCount;

  // Check if max attempts reached
  bool get isMaxAttemptsReached => _attemptCount >= _maxAttempts;

  // Set loading state
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error message
  void setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Increment attempt count
  void incrementAttemptCount() {
    _attemptCount++;
    notifyListeners();
  }

  // Reset captcha
  void resetCaptcha() {
    _sliderController.create();
    _errorMessage = null;
    _attemptCount = 0;
    _isLoading = false;
    notifyListeners();
  }

  // Reset slider only (without resetting attempt count)
  void resetSliderOnly() {
    _sliderController.create();
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  // Process captcha verification
  Future<bool> verifyCaptcha(bool value) async {
    // Prevent multiple attempts while processing
    if (_isLoading) return false;

    setLoading(true);
    setErrorMessage(null);
    incrementAttemptCount();

    // Simulate verification delay
    await Future.delayed(const Duration(milliseconds: 1000));

    setLoading(false);

    // Check if max attempts reached
    if (isMaxAttemptsReached) {
      setErrorMessage(
          'Terlalu banyak percobaan. Silakan tutup modal dan coba lagi.');
      return false;
    }

    // Add random failure for demonstration (30% chance to fail)
    final random = DateTime.now().millisecondsSinceEpoch % 10;
    final shouldFail = random < 3; // 30% chance to fail

    if (value && !shouldFail) {
      // Success
      await Future.delayed(const Duration(milliseconds: 300));
      return true;
    } else {
      // Failed - show error and reset
      setErrorMessage(shouldFail
          ? 'Verifikasi gagal. Sisa percobaan: $remainingAttempts'
          : 'Captcha tidak selesai. Geser slider hingga ujung. Sisa percobaan: $remainingAttempts');

      // Reset the slider after a delay
      Future.delayed(const Duration(milliseconds: 2000), () {
        resetSliderOnly();
      });

      return false;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
