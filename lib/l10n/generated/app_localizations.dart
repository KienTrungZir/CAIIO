import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CAIIO'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart AI Food Scanner & Calorie Tracker'**
  String get appTagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navScan.
  ///
  /// In en, this message translates to:
  /// **'Live Scan'**
  String get navScan;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Foods'**
  String get navSearch;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @todayCalories.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Calories'**
  String get todayCalories;

  /// No description provided for @caloriesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} kcal left'**
  String caloriesRemaining(int count);

  /// No description provided for @caloriesExceeded.
  ///
  /// In en, this message translates to:
  /// **'Over by {count} kcal'**
  String caloriesExceeded(int count);

  /// No description provided for @consumed.
  ///
  /// In en, this message translates to:
  /// **'Consumed'**
  String get consumed;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @carbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbs;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @fiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// No description provided for @todayMeals.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Meals'**
  String get todayMeals;

  /// No description provided for @noMealsYet.
  ///
  /// In en, this message translates to:
  /// **'No meals logged today. Tap Live Scan or Foods to add!'**
  String get noMealsYet;

  /// No description provided for @breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfast;

  /// No description provided for @lunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get lunch;

  /// No description provided for @dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinner;

  /// No description provided for @snack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get snack;

  /// No description provided for @liveScanTitle.
  ///
  /// In en, this message translates to:
  /// **'CAIIO Live Scan'**
  String get liveScanTitle;

  /// No description provided for @liveMode.
  ///
  /// In en, this message translates to:
  /// **'Live Camera'**
  String get liveMode;

  /// No description provided for @photoMode.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoMode;

  /// No description provided for @detectedFoods.
  ///
  /// In en, this message translates to:
  /// **'Detected Foods ({count})'**
  String detectedFoods(int count);

  /// No description provided for @tapFoodForDetails.
  ///
  /// In en, this message translates to:
  /// **'Tap any detected food tag to view full nutrition details'**
  String get tapFoodForDetails;

  /// No description provided for @analyzingFrame.
  ///
  /// In en, this message translates to:
  /// **'Analyzing food with AI...'**
  String get analyzingFrame;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera is unavailable on this device/emulator. You can run Demo Live Scan or pick a photo from gallery.'**
  String get cameraUnavailable;

  /// No description provided for @runDemoScan.
  ///
  /// In en, this message translates to:
  /// **'Run Demo Live Scan'**
  String get runDemoScan;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Pick Photo'**
  String get pickFromGallery;

  /// No description provided for @capturePhoto.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capturePhoto;

  /// No description provided for @stopLiveScan.
  ///
  /// In en, this message translates to:
  /// **'Pause Scan'**
  String get stopLiveScan;

  /// No description provided for @startLiveScan.
  ///
  /// In en, this message translates to:
  /// **'Start Live Scan'**
  String get startLiveScan;

  /// No description provided for @foodDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Details'**
  String get foodDetailTitle;

  /// No description provided for @servingSize.
  ///
  /// In en, this message translates to:
  /// **'Serving Size'**
  String get servingSize;

  /// No description provided for @servingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} serving(s)'**
  String servingsCount(String count);

  /// No description provided for @addToMeal.
  ///
  /// In en, this message translates to:
  /// **'Add to Meal'**
  String get addToMeal;

  /// No description provided for @addedToMeal.
  ///
  /// In en, this message translates to:
  /// **'Added {food} to {meal}'**
  String addedToMeal(String food, String meal);

  /// No description provided for @nutriScore.
  ///
  /// In en, this message translates to:
  /// **'Nutri-Score'**
  String get nutriScore;

  /// No description provided for @ingredients.
  ///
  /// In en, this message translates to:
  /// **'Key Ingredients'**
  String get ingredients;

  /// No description provided for @healthTip.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Tip'**
  String get healthTip;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Vietnamese or global foods...'**
  String get searchHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @vietnameseFood.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get vietnameseFood;

  /// No description provided for @healthyFood.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get healthyFood;

  /// No description provided for @fastFood.
  ///
  /// In en, this message translates to:
  /// **'Fast Food'**
  String get fastFood;

  /// No description provided for @drinks.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get drinks;

  /// No description provided for @weeklyCalories.
  ///
  /// In en, this message translates to:
  /// **'7-Day Calorie Intake'**
  String get weeklyCalories;

  /// No description provided for @macroBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Macro Breakdown'**
  String get macroBreakdown;

  /// No description provided for @averageDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily Avg'**
  String get averageDaily;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'Healthy Streak'**
  String get streakDays;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String daysUnit(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & Profile'**
  String get settingsTitle;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get vietnamese;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @bodyProfile.
  ///
  /// In en, this message translates to:
  /// **'Body Profile & Goal (BMR/TDEE)'**
  String get bodyProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @weightKg.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get weightKg;

  /// No description provided for @heightCm.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get heightCm;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get ageYears;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @goal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get goal;

  /// No description provided for @goalLose.
  ///
  /// In en, this message translates to:
  /// **'Lose Weight'**
  String get goalLose;

  /// No description provided for @goalMaintain.
  ///
  /// In en, this message translates to:
  /// **'Maintain'**
  String get goalMaintain;

  /// No description provided for @goalGain.
  ///
  /// In en, this message translates to:
  /// **'Gain Muscle'**
  String get goalGain;

  /// No description provided for @saveProfile.
  ///
  /// In en, this message translates to:
  /// **'Save & Recalculate'**
  String get saveProfile;

  /// No description provided for @dailyGoalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Daily target updated to {kcal} kcal'**
  String dailyGoalUpdated(int kcal);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String confidence(int percent);

  /// No description provided for @quickAdd.
  ///
  /// In en, this message translates to:
  /// **'Quick Add'**
  String get quickAdd;

  /// No description provided for @clearAllMeals.
  ///
  /// In en, this message translates to:
  /// **'Reset Today\'s Log'**
  String get clearAllMeals;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
