import 'package:flutter_test/flutter_test.dart';
import 'package:truelearn/core/services/app_locale_timezone.dart';

void main() {
  test('built-in translations preserve UTF-8 text for supported locales', () {
    expect(AppStrings.tr('home', 'hi'), 'होम');
    expect(AppStrings.tr('profile', 'ar'), 'الملف الشخصي');
    expect(AppStrings.tr('account_settings', 'fr'), 'Paramètres');
    expect(AppStrings.tr('notifications', 'xx'), 'Notifications');
  });
}
