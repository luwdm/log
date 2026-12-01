import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'arb/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Add project
  ///
  /// In en, this message translates to:
  /// **'Add Project'**
  String get addProject;

  /// Add task
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTask;

  /// cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// add
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// update
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// title
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// tasks
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// What did you accomplish
  ///
  /// In en, this message translates to:
  /// **'What did you accomplish today?'**
  String get whatDidYouAccomplishToday;

  /// What can you improve
  ///
  /// In en, this message translates to:
  /// **'What can you improve? (optional)'**
  String get whatCanYouImproveOptional;

  /// doYouHaveAnyIdeasOrThought
  ///
  /// In en, this message translates to:
  /// **'Any ideas? (optional)'**
  String get anyIdeasOptional;

  /// whatsTheNextStep
  ///
  /// In en, this message translates to:
  /// **'What\'s the next step?'**
  String get whatsTheNextStep;

  /// Add log
  ///
  /// In en, this message translates to:
  /// **'Add Log'**
  String get addLog;

  /// accomplishments
  ///
  /// In en, this message translates to:
  /// **'Accomplishments'**
  String get accomplishments;

  /// nextStep
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// ideas
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get ideas;

  /// Planned improvements
  ///
  /// In en, this message translates to:
  /// **'Planned improvements'**
  String get plannedImprovements;

  /// logs
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// Logster intro
  ///
  /// In en, this message translates to:
  /// **'Logster is a journal app that helps you to track your daily accomplishments, your ideas to improve and planning the next big step for your day.'**
  String get logsterIntro;

  /// intro
  ///
  /// In en, this message translates to:
  /// **'Intro'**
  String get intro;

  /// Log list item date format
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String logDateFormat(DateTime date);

  /// Info when user is about to delete the log
  ///
  /// In en, this message translates to:
  /// **'This log will be deleted permanently. Are you sure?'**
  String get infoWhenUserIsAboutToDeleteTheLog;

  /// Delete log
  ///
  /// In en, this message translates to:
  /// **'Delete Log'**
  String get deleteLog;

  /// This field is required
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get thisFieldIsRequired;

  /// Hint of the input to add a task
  ///
  /// In en, this message translates to:
  /// **'What needs to be done?'**
  String get whatNeedsToBeDone;

  /// Header of the open tasks, the most important one first
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openTasks;

  /// Header of the completed tasks
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get completedTasks;

  /// Shown when there are no open tasks
  ///
  /// In en, this message translates to:
  /// **'No open tasks. Add one above.'**
  String get noOpenTasks;

  /// Tooltip of the drag handle of an open task
  ///
  /// In en, this message translates to:
  /// **'Drag to prioritize'**
  String get dragToPrioritize;

  /// Tooltip of the delete task button
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTask;

  /// Date a task was completed
  ///
  /// In en, this message translates to:
  /// **'Done on {date}'**
  String taskCompletedOnDateFormat(DateTime date);

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;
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
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
