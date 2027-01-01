import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aafiya/localization/app_localizations.dart';
import 'package:aafiya/models/user_profile.dart';
import 'package:aafiya/services/database_service.dart';
import 'package:aafiya/data/sample_data.dart';

void main() {
  test('UserProfile BMI calculation is accurate', () {
    const user = UserProfile(
      firstName: 'Amina',
      lastName: 'Hassan',
      email: 'amina@aafiya.app',
      heightCm: 168,
      weightKg: 64,
    );
    expect(user.bmi, closeTo(22.68, 0.05));
    expect(user.bmiCategoryKey, 'bmi_normal');
  });

  test('Password hashing is deterministic and non-plaintext', () {
    final h1 = DatabaseService.hashPassword('123456');
    final h2 = DatabaseService.hashPassword('123456');
    expect(h1, equals(h2));
    expect(h1, isNot(equals('123456')));
    expect(h1.length, 64); // SHA-256 hex
  });

  test('Localization provides both English and Arabic strings', () {
    final en = AppLocalizations(const Locale('en'));
    final ar = AppLocalizations(const Locale('ar'));
    expect(en.t('app_name'), 'AAFIYA');
    expect(ar.t('app_name'), 'عَافِيَة');
    expect(en.isArabic, isFalse);
    expect(ar.isArabic, isTrue);
  });

  test('SampleData contains workouts, exercises, and halal meals', () {
    expect(SampleData.workoutPlans.length, greaterThanOrEqualTo(3));
    expect(SampleData.exercises.length, greaterThanOrEqualTo(6));
    expect(SampleData.meals.length, greaterThanOrEqualTo(5));
  });
}
