// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CAIIO';

  @override
  String get appTagline => 'Smart AI Food Scanner & Calorie Tracker';

  @override
  String get navHome => 'Home';

  @override
  String get navScan => 'Live Scan';

  @override
  String get navSearch => 'Foods';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get todayCalories => 'Today\'s Calories';

  @override
  String caloriesRemaining(int count) {
    return '$count kcal left';
  }

  @override
  String caloriesExceeded(int count) {
    return 'Over by $count kcal';
  }

  @override
  String get consumed => 'Consumed';

  @override
  String get target => 'Target';

  @override
  String get carbs => 'Carbs';

  @override
  String get protein => 'Protein';

  @override
  String get fat => 'Fat';

  @override
  String get fiber => 'Fiber';

  @override
  String get todayMeals => 'Today\'s Meals';

  @override
  String get noMealsYet =>
      'No meals logged today. Tap Live Scan or Foods to add!';

  @override
  String get breakfast => 'Breakfast';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Dinner';

  @override
  String get snack => 'Snack';

  @override
  String get liveScanTitle => 'CAIIO Live Scan';

  @override
  String get liveMode => 'Live Camera';

  @override
  String get photoMode => 'Photo';

  @override
  String detectedFoods(int count) {
    return 'Detected Foods ($count)';
  }

  @override
  String get tapFoodForDetails =>
      'Tap any detected food tag to view full nutrition details';

  @override
  String get analyzingFrame => 'Analyzing food with AI...';

  @override
  String get cameraUnavailable =>
      'Camera is unavailable on this device/emulator. You can run Demo Live Scan or pick a photo from gallery.';

  @override
  String get runDemoScan => 'Run Demo Live Scan';

  @override
  String get pickFromGallery => 'Pick Photo';

  @override
  String get capturePhoto => 'Capture';

  @override
  String get stopLiveScan => 'Pause Scan';

  @override
  String get startLiveScan => 'Start Live Scan';

  @override
  String get foodDetailTitle => 'Nutrition Details';

  @override
  String get servingSize => 'Serving Size';

  @override
  String servingsCount(String count) {
    return '$count serving(s)';
  }

  @override
  String get addToMeal => 'Add to Meal';

  @override
  String addedToMeal(String food, String meal) {
    return 'Added $food to $meal';
  }

  @override
  String get nutriScore => 'Nutri-Score';

  @override
  String get ingredients => 'Key Ingredients';

  @override
  String get healthTip => 'Nutrition Tip';

  @override
  String get searchHint => 'Search Vietnamese or global foods...';

  @override
  String get allCategories => 'All';

  @override
  String get vietnameseFood => 'Vietnamese';

  @override
  String get healthyFood => 'Healthy';

  @override
  String get fastFood => 'Fast Food';

  @override
  String get drinks => 'Drinks';

  @override
  String get weeklyCalories => '7-Day Calorie Intake';

  @override
  String get macroBreakdown => 'Today\'s Macro Breakdown';

  @override
  String get averageDaily => 'Daily Avg';

  @override
  String get streakDays => 'Healthy Streak';

  @override
  String daysUnit(int count) {
    return '$count days';
  }

  @override
  String get settingsTitle => 'Settings & Profile';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get english => 'English';

  @override
  String get bodyProfile => 'Body Profile & Goal (BMR/TDEE)';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get weightKg => 'Weight (kg)';

  @override
  String get heightCm => 'Height (cm)';

  @override
  String get ageYears => 'Age';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get goal => 'Goal';

  @override
  String get goalLose => 'Lose Weight';

  @override
  String get goalMaintain => 'Maintain';

  @override
  String get goalGain => 'Gain Muscle';

  @override
  String get saveProfile => 'Save & Recalculate';

  @override
  String dailyGoalUpdated(int kcal) {
    return 'Daily target updated to $kcal kcal';
  }

  @override
  String get retry => 'Retry';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get delete => 'Delete';

  @override
  String confidence(int percent) {
    return '$percent% match';
  }

  @override
  String get quickAdd => 'Quick Add';

  @override
  String get clearAllMeals => 'Reset Today\'s Log';
}
