import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @configurationBackup.
  ///
  /// In en, this message translates to:
  /// **'Configuration backup'**
  String get configurationBackup;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export configuration'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In en, this message translates to:
  /// **'Import configuration'**
  String get backupImport;

  /// No description provided for @backupPreview.
  ///
  /// In en, this message translates to:
  /// **'Import preview'**
  String get backupPreview;

  /// No description provided for @backupUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock backup'**
  String get backupUnlock;

  /// No description provided for @backupPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase'**
  String get backupPassphrase;

  /// No description provided for @backupNewPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Backup passphrase (at least 12 characters)'**
  String get backupNewPassphrase;

  /// No description provided for @backupConfirmPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get backupConfirmPassphrase;

  /// No description provided for @backupPassphraseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter backup passphrase'**
  String get backupPassphraseHint;

  /// No description provided for @backupConfirmPassphraseHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the same passphrase'**
  String get backupConfirmPassphraseHint;

  /// No description provided for @backupReplacementAiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter API key for the new AI address'**
  String get backupReplacementAiKeyHint;

  /// No description provided for @backupPassphraseMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases do not match.'**
  String get backupPassphraseMismatch;

  /// No description provided for @backupWithCredentials.
  ///
  /// In en, this message translates to:
  /// **'Includes credentials'**
  String get backupWithCredentials;

  /// No description provided for @backupIncludeCredentials.
  ///
  /// In en, this message translates to:
  /// **'Include credentials'**
  String get backupIncludeCredentials;

  /// No description provided for @backupWithoutCredentials.
  ///
  /// In en, this message translates to:
  /// **'No credentials'**
  String get backupWithoutCredentials;

  /// No description provided for @backupDavSummary.
  ///
  /// In en, this message translates to:
  /// **'Add: {added}; skip duplicates: {skipped}'**
  String backupDavSummary(int added, int skipped);

  /// No description provided for @backupSmbSummary.
  ///
  /// In en, this message translates to:
  /// **'Add: {added}; skip duplicates: {skipped}'**
  String backupSmbSummary(int added, int skipped);

  /// No description provided for @backupOverwrite.
  ///
  /// In en, this message translates to:
  /// **'Replace local settings'**
  String get backupOverwrite;

  /// No description provided for @backupReplacementAiKey.
  ///
  /// In en, this message translates to:
  /// **'API key for the new AI address'**
  String get backupReplacementAiKey;

  /// No description provided for @backupImported.
  ///
  /// In en, this message translates to:
  /// **'Configuration imported.'**
  String get backupImported;

  /// No description provided for @backupExported.
  ///
  /// In en, this message translates to:
  /// **'Configuration exported.'**
  String get backupExported;

  /// No description provided for @backupInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid configuration backup.'**
  String get backupInvalid;

  /// No description provided for @backupUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Unsupported configuration backup version or encryption.'**
  String get backupUnsupported;

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Configuration backup exceeds 2 MB.'**
  String get backupTooLarge;

  /// No description provided for @backupUnlockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not unlock backup. Check the passphrase and file.'**
  String get backupUnlockFailed;

  /// No description provided for @backupImportChanged.
  ///
  /// In en, this message translates to:
  /// **'Local settings changed. Reopen the import preview and try again.'**
  String get backupImportChanged;

  /// No description provided for @backupRollbackFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed and some changes could not be restored. Check your settings.'**
  String get backupRollbackFailed;

  /// No description provided for @backupImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import configuration.'**
  String get backupImportFailed;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export configuration.'**
  String get backupExportFailed;

  /// No description provided for @scrapeStartScan.
  ///
  /// In en, this message translates to:
  /// **'Start scan'**
  String get scrapeStartScan;

  /// No description provided for @scrapeScanScope.
  ///
  /// In en, this message translates to:
  /// **'Scan scope'**
  String get scrapeScanScope;

  /// No description provided for @folderLocation.
  ///
  /// In en, this message translates to:
  /// **'New folder location'**
  String get folderLocation;

  /// No description provided for @folderLocationInside.
  ///
  /// In en, this message translates to:
  /// **'Inside each folder'**
  String get folderLocationInside;

  /// No description provided for @folderLocationParent.
  ///
  /// In en, this message translates to:
  /// **'Parent folder'**
  String get folderLocationParent;

  /// No description provided for @addDirectories.
  ///
  /// In en, this message translates to:
  /// **'Add folders'**
  String get addDirectories;

  /// No description provided for @removeSelectedDirectory.
  ///
  /// In en, this message translates to:
  /// **'Remove folder: {name}'**
  String removeSelectedDirectory(String name);

  /// No description provided for @assistantEmptyTitleMultiple.
  ///
  /// In en, this message translates to:
  /// **'How should these folders be organized?'**
  String get assistantEmptyTitleMultiple;

  /// No description provided for @assistantPromptOrganizeMultiple.
  ///
  /// In en, this message translates to:
  /// **'Identify and organize these folders'**
  String get assistantPromptOrganizeMultiple;

  /// No description provided for @selectAllDirectories.
  ///
  /// In en, this message translates to:
  /// **'Select folders'**
  String get selectAllDirectories;

  /// No description provided for @clearDirectorySelection.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get clearDirectorySelection;

  /// No description provided for @selectedDirectoryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} folders selected'**
  String selectedDirectoryCount(int count);

  /// No description provided for @organizeSelectedDirectories.
  ///
  /// In en, this message translates to:
  /// **'Organize selected folders ({count})'**
  String organizeSelectedDirectories(int count);

  /// No description provided for @includeSubdirectories.
  ///
  /// In en, this message translates to:
  /// **'Include subdirectories'**
  String get includeSubdirectories;

  /// No description provided for @analysisBatchProgress.
  ///
  /// In en, this message translates to:
  /// **'Analyzing batch {progress}'**
  String analysisBatchProgress(String progress);

  /// No description provided for @noVideoFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No video files found. Check the selected folder or enable subdirectories.'**
  String get noVideoFilesFound;

  /// No description provided for @cleanupCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cleanup cancelled'**
  String get cleanupCancelled;

  /// No description provided for @cleanupOutsideScope.
  ///
  /// In en, this message translates to:
  /// **'Folder is outside the cleanup scope'**
  String get cleanupOutsideScope;

  /// No description provided for @cleanupScanStopped.
  ///
  /// In en, this message translates to:
  /// **'Scan stopped: {error}'**
  String cleanupScanStopped(String error);

  /// No description provided for @cleanupCompleted.
  ///
  /// In en, this message translates to:
  /// **'Cleanup complete: deleted {deleted} empty folders, skipped {skipped} folders'**
  String cleanupCompleted(String deleted, String skipped);

  /// No description provided for @cleanupStopped.
  ///
  /// In en, this message translates to:
  /// **'Cleanup stopped: deleted {deleted} empty folders, skipped {skipped} folders; {error}'**
  String cleanupStopped(String deleted, String skipped, String error);

  /// No description provided for @analyzeRecursiveDetail.
  ///
  /// In en, this message translates to:
  /// **'All subdirectories will be scanned. Directory paths, video filenames and your instructions will be sent to the configured AI service; file contents will not be uploaded. Suggestions require confirmation before execution.'**
  String get analyzeRecursiveDetail;

  /// No description provided for @cleanEmptyDirectories.
  ///
  /// In en, this message translates to:
  /// **'Clean empty folders'**
  String get cleanEmptyDirectories;

  /// No description provided for @scanningOrCleaning.
  ///
  /// In en, this message translates to:
  /// **'Scanning / cleaning…'**
  String get scanningOrCleaning;

  /// No description provided for @noEmptyDirectories.
  ///
  /// In en, this message translates to:
  /// **'No empty folders found'**
  String get noEmptyDirectories;

  /// No description provided for @emptyDirectoriesFound.
  ///
  /// In en, this message translates to:
  /// **'Found {count} empty folders'**
  String emptyDirectoriesFound(int count);

  /// No description provided for @cleanSelectedDirectories.
  ///
  /// In en, this message translates to:
  /// **'Clean selected ({count})'**
  String cleanSelectedDirectories(int count);

  /// No description provided for @confirmDeleteEmptyDirectories.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get confirmDeleteEmptyDirectories;

  /// No description provided for @emptyDirectoryDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'Selected folders will be deleted permanently, deepest first. Contents are checked again before deletion; non-empty folders are skipped. File server folder deletion can be recursive: do not write files into these folders during cleanup.'**
  String get emptyDirectoryDeleteWarning;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Azusa'**
  String get appTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @components.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get components;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examples;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore components'**
  String get explore;

  /// No description provided for @openTasks.
  ///
  /// In en, this message translates to:
  /// **'Open task workspace'**
  String get openTasks;

  /// No description provided for @allTasks.
  ///
  /// In en, this message translates to:
  /// **'All tasks'**
  String get allTasks;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get pending;

  /// No description provided for @taskWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Task workspace'**
  String get taskWorkspace;

  /// No description provided for @newTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get newTask;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTask;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @requiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get requiredTitle;

  /// No description provided for @searchTasks.
  ///
  /// In en, this message translates to:
  /// **'Search tasks…'**
  String get searchTasks;

  /// No description provided for @emptyTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get emptyTasks;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results'**
  String get noResults;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This task will be removed from this device.'**
  String get deleteBody;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No due date'**
  String get noDate;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something needs attention'**
  String get errorTitle;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @storageError.
  ///
  /// In en, this message translates to:
  /// **'Could not save or read local data. Your current input is preserved. Please try again.'**
  String get storageError;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Check your network and try again.'**
  String get networkError;

  /// No description provided for @timeoutError.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please try again.'**
  String get timeoutError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'The server returned an error. Please try again.'**
  String get serverError;

  /// No description provided for @invalidDataError.
  ///
  /// In en, this message translates to:
  /// **'The response or configuration is invalid.'**
  String get invalidDataError;

  /// No description provided for @cancelledError.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get cancelledError;

  /// No description provided for @searchComponents.
  ///
  /// In en, this message translates to:
  /// **'Search components…'**
  String get searchComponents;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @basic.
  ///
  /// In en, this message translates to:
  /// **'Essentials'**
  String get basic;

  /// No description provided for @input.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get input;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @navigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get navigation;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get preview;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get source;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @documentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get documentation;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @defaultState.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultState;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get action;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @sampleText.
  ///
  /// In en, this message translates to:
  /// **'Make room for good ideas.'**
  String get sampleText;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitted.
  ///
  /// In en, this message translates to:
  /// **'Form submitted'**
  String get submitted;

  /// No description provided for @optionA.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get optionA;

  /// No description provided for @optionB.
  ///
  /// In en, this message translates to:
  /// **'Develop'**
  String get optionB;

  /// No description provided for @optionC.
  ///
  /// In en, this message translates to:
  /// **'Ship'**
  String get optionC;

  /// No description provided for @openOverlay.
  ///
  /// In en, this message translates to:
  /// **'Open overlay'**
  String get openOverlay;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get fontSize;

  /// No description provided for @fontSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get fontSizeSmall;

  /// No description provided for @fontSizeStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get fontSizeStandard;

  /// No description provided for @fontSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get fontSizeLarge;

  /// No description provided for @fontSizePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get fontSizePreview;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @namingLanguage.
  ///
  /// In en, this message translates to:
  /// **'Naming language'**
  String get namingLanguage;

  /// No description provided for @namingFormat.
  ///
  /// In en, this message translates to:
  /// **'Naming format'**
  String get namingFormat;

  /// No description provided for @namingFormatStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get namingFormatStandard;

  /// No description provided for @namingFormatCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get namingFormatCompact;

  /// No description provided for @namingFormatDotted.
  ///
  /// In en, this message translates to:
  /// **'Dot-separated'**
  String get namingFormatDotted;

  /// No description provided for @namingFormatDottedCompact.
  ///
  /// In en, this message translates to:
  /// **'Dot-separated - compact'**
  String get namingFormatDottedCompact;

  /// No description provided for @namingFormatExamples.
  ///
  /// In en, this message translates to:
  /// **'Naming format examples'**
  String get namingFormatExamples;

  /// No description provided for @namingExampleMovieStandard.
  ///
  /// In en, this message translates to:
  /// **'Interstellar (2014).mkv'**
  String get namingExampleMovieStandard;

  /// No description provided for @namingExampleMovieDotted.
  ///
  /// In en, this message translates to:
  /// **'Interstellar.2014.mkv'**
  String get namingExampleMovieDotted;

  /// No description provided for @namingExampleTvStandard.
  ///
  /// In en, this message translates to:
  /// **'Breaking Bad - S01E01 - Pilot.mkv'**
  String get namingExampleTvStandard;

  /// No description provided for @namingExampleTvCompact.
  ///
  /// In en, this message translates to:
  /// **'Breaking Bad - S01E01.mkv'**
  String get namingExampleTvCompact;

  /// No description provided for @namingExampleTvDotted.
  ///
  /// In en, this message translates to:
  /// **'Breaking.Bad.S01E01.Pilot.mkv'**
  String get namingExampleTvDotted;

  /// No description provided for @namingExampleTvDottedCompact.
  ///
  /// In en, this message translates to:
  /// **'Breaking.Bad.S01E01.mkv'**
  String get namingExampleTvDottedCompact;

  /// No description provided for @organizeSeries.
  ///
  /// In en, this message translates to:
  /// **'Organize media'**
  String get organizeSeries;

  /// No description provided for @sortDirectory.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sortDirectory;

  /// No description provided for @viewOnTmdb.
  ///
  /// In en, this message translates to:
  /// **'View on TMDB'**
  String get viewOnTmdb;

  /// No description provided for @originalPath.
  ///
  /// In en, this message translates to:
  /// **'Original path'**
  String get originalPath;

  /// No description provided for @newPath.
  ///
  /// In en, this message translates to:
  /// **'New path'**
  String get newPath;

  /// No description provided for @copyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get copyPath;

  /// No description provided for @completedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Completed at {time}'**
  String completedAtTime(String time);

  /// No description provided for @stopSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Stop generating'**
  String get stopSuggestions;

  /// No description provided for @suggestionsCancelled.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions cancelled'**
  String get suggestionsCancelled;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortModified.
  ///
  /// In en, this message translates to:
  /// **'Modified'**
  String get sortModified;

  /// No description provided for @sortSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get sortSize;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @parentDirectories.
  ///
  /// In en, this message translates to:
  /// **'Parent directories'**
  String get parentDirectories;

  /// No description provided for @sortNameAscending.
  ///
  /// In en, this message translates to:
  /// **'Name: A to Z'**
  String get sortNameAscending;

  /// No description provided for @sortNameDescending.
  ///
  /// In en, this message translates to:
  /// **'Name: Z to A'**
  String get sortNameDescending;

  /// No description provided for @sortModifiedDescending.
  ///
  /// In en, this message translates to:
  /// **'Modified: newest first'**
  String get sortModifiedDescending;

  /// No description provided for @sortModifiedAscending.
  ///
  /// In en, this message translates to:
  /// **'Modified: oldest first'**
  String get sortModifiedAscending;

  /// No description provided for @sortSizeDescending.
  ///
  /// In en, this message translates to:
  /// **'Size: largest first'**
  String get sortSizeDescending;

  /// No description provided for @sortSizeAscending.
  ///
  /// In en, this message translates to:
  /// **'Size: smallest first'**
  String get sortSizeAscending;

  /// No description provided for @sortSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save sort settings. Try again'**
  String get sortSaveFailed;

  /// No description provided for @executionHistory.
  ///
  /// In en, this message translates to:
  /// **'Execution history'**
  String get executionHistory;

  /// No description provided for @aiUsage.
  ///
  /// In en, this message translates to:
  /// **'AI usage'**
  String get aiUsage;

  /// No description provided for @switchLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light mode'**
  String get switchLight;

  /// No description provided for @switchDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark mode'**
  String get switchDark;

  /// No description provided for @minimizeWindow.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimizeWindow;

  /// No description provided for @maximizeWindow.
  ///
  /// In en, this message translates to:
  /// **'Maximize / Restore'**
  String get maximizeWindow;

  /// No description provided for @previousStep.
  ///
  /// In en, this message translates to:
  /// **'Back to previous step'**
  String get previousStep;

  /// No description provided for @saveThemeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save theme. Please try again.'**
  String get saveThemeFailed;

  /// No description provided for @fileServers.
  ///
  /// In en, this message translates to:
  /// **'File Servers'**
  String get fileServers;

  /// No description provided for @addFileServer.
  ///
  /// In en, this message translates to:
  /// **'Add file server'**
  String get addFileServer;

  /// No description provided for @fileServerType.
  ///
  /// In en, this message translates to:
  /// **'File server type'**
  String get fileServerType;

  /// No description provided for @noFileServers.
  ///
  /// In en, this message translates to:
  /// **'No file servers configured.'**
  String get noFileServers;

  /// No description provided for @manageFileServers.
  ///
  /// In en, this message translates to:
  /// **'Manage file servers'**
  String get manageFileServers;

  /// No description provided for @webdavUrl.
  ///
  /// In en, this message translates to:
  /// **'WebDAV URL'**
  String get webdavUrl;

  /// No description provided for @webdavConnection.
  ///
  /// In en, this message translates to:
  /// **'WebDAV connection'**
  String get webdavConnection;

  /// No description provided for @manageWebdavConnections.
  ///
  /// In en, this message translates to:
  /// **'Manage connections'**
  String get manageWebdavConnections;

  /// No description provided for @switchConnection.
  ///
  /// In en, this message translates to:
  /// **'Switch connection'**
  String get switchConnection;

  /// No description provided for @searchConnections.
  ///
  /// In en, this message translates to:
  /// **'Search connections'**
  String get searchConnections;

  /// No description provided for @noConnectionsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching connections'**
  String get noConnectionsFound;

  /// No description provided for @useConnection.
  ///
  /// In en, this message translates to:
  /// **'Use connection'**
  String get useConnection;

  /// No description provided for @connectionActions.
  ///
  /// In en, this message translates to:
  /// **'Connection actions for {name}'**
  String connectionActions(String name);

  /// No description provided for @connectionName.
  ///
  /// In en, this message translates to:
  /// **'Connection name'**
  String get connectionName;

  /// No description provided for @connectionNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a connection name'**
  String get connectionNameHint;

  /// No description provided for @webdavUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a WebDAV URL'**
  String get webdavUrlHint;

  /// No description provided for @smbHost.
  ///
  /// In en, this message translates to:
  /// **'SMB host'**
  String get smbHost;

  /// No description provided for @smbHostHint.
  ///
  /// In en, this message translates to:
  /// **'For example, nas.local or 192.168.1.10'**
  String get smbHostHint;

  /// No description provided for @smbShare.
  ///
  /// In en, this message translates to:
  /// **'Share name'**
  String get smbShare;

  /// No description provided for @smbShareHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Media (not a path)'**
  String get smbShareHint;

  /// No description provided for @smbDomain.
  ///
  /// In en, this message translates to:
  /// **'Domain or workgroup (optional)'**
  String get smbDomain;

  /// No description provided for @smbDomainHint.
  ///
  /// In en, this message translates to:
  /// **'For example, WORKGROUP'**
  String get smbDomainHint;

  /// No description provided for @smbHostInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a DNS name or IPv4 address without a scheme, path, or port.'**
  String get smbHostInvalid;

  /// No description provided for @smbShareInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid share name, not a path.'**
  String get smbShareInvalid;

  /// No description provided for @smbUsernameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid SMB username and specify the domain separately.'**
  String get smbUsernameInvalid;

  /// No description provided for @smbErrorUnsafePath.
  ///
  /// In en, this message translates to:
  /// **'The SMB path is invalid or unsafe.'**
  String get smbErrorUnsafePath;

  /// No description provided for @smbErrorRootMutation.
  ///
  /// In en, this message translates to:
  /// **'The root of an SMB share cannot be modified.'**
  String get smbErrorRootMutation;

  /// No description provided for @smbErrorReparsePoint.
  ///
  /// In en, this message translates to:
  /// **'SMB symbolic links and reparse points are not supported.'**
  String get smbErrorReparsePoint;

  /// No description provided for @smbErrorIncompleteListing.
  ///
  /// In en, this message translates to:
  /// **'The SMB directory listing could not be verified.'**
  String get smbErrorIncompleteListing;

  /// No description provided for @smbErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The SMB file, directory, or share was not found.'**
  String get smbErrorNotFound;

  /// No description provided for @smbErrorAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'The SMB destination already exists.'**
  String get smbErrorAlreadyExists;

  /// No description provided for @smbErrorAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access to the SMB resource was denied.'**
  String get smbErrorAccessDenied;

  /// No description provided for @smbErrorAuthentication.
  ///
  /// In en, this message translates to:
  /// **'SMB authentication failed.'**
  String get smbErrorAuthentication;

  /// No description provided for @smbErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The SMB request timed out.'**
  String get smbErrorTimeout;

  /// No description provided for @smbErrorConnection.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the SMB share.'**
  String get smbErrorConnection;

  /// No description provided for @smbErrorNotDirectory.
  ///
  /// In en, this message translates to:
  /// **'The SMB path is not a directory.'**
  String get smbErrorNotDirectory;

  /// No description provided for @smbErrorIsDirectory.
  ///
  /// In en, this message translates to:
  /// **'The SMB path is a directory.'**
  String get smbErrorIsDirectory;

  /// No description provided for @smbErrorNotEmpty.
  ///
  /// In en, this message translates to:
  /// **'The SMB directory is not empty.'**
  String get smbErrorNotEmpty;

  /// No description provided for @smbErrorBusy.
  ///
  /// In en, this message translates to:
  /// **'The SMB file or server is busy.'**
  String get smbErrorBusy;

  /// No description provided for @smbErrorDiskFull.
  ///
  /// In en, this message translates to:
  /// **'The SMB share is out of space.'**
  String get smbErrorDiskFull;

  /// No description provided for @smbErrorUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The SMB server or client does not support this operation.'**
  String get smbErrorUnsupported;

  /// No description provided for @smbErrorClosed.
  ///
  /// In en, this message translates to:
  /// **'The SMB connection is closed.'**
  String get smbErrorClosed;

  /// No description provided for @smbErrorInvalidLength.
  ///
  /// In en, this message translates to:
  /// **'The SMB upload length is invalid.'**
  String get smbErrorInvalidLength;

  /// No description provided for @smbErrorTransferLength.
  ///
  /// In en, this message translates to:
  /// **'The SMB upload length does not match the data received.'**
  String get smbErrorTransferLength;

  /// No description provided for @smbErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'The SMB operation failed.'**
  String get smbErrorFailed;

  /// No description provided for @usernameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a username'**
  String get usernameHint;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a password'**
  String get passwordHint;

  /// No description provided for @invalidCredentialVault.
  ///
  /// In en, this message translates to:
  /// **'The credential vault format is invalid'**
  String get invalidCredentialVault;

  /// No description provided for @aiUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an AI service URL'**
  String get aiUrlHint;

  /// No description provided for @modelNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a model name'**
  String get modelNameHint;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an API Key'**
  String get apiKeyHint;

  /// No description provided for @tmdbTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Enter an API Key or Read Access Token'**
  String get tmdbTokenHint;

  /// No description provided for @proxyUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a proxy URL'**
  String get proxyUrlHint;

  /// No description provided for @addWebdavConnection.
  ///
  /// In en, this message translates to:
  /// **'Add WebDAV'**
  String get addWebdavConnection;

  /// No description provided for @currentConnection.
  ///
  /// In en, this message translates to:
  /// **'Current connection'**
  String get currentConnection;

  /// No description provided for @editConnection.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editConnection;

  /// No description provided for @deleteConnection.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteConnection;

  /// No description provided for @discardConnectionPreview.
  ///
  /// In en, this message translates to:
  /// **'Discard the current rename preview and change connection?'**
  String get discardConnectionPreview;

  /// No description provided for @deleteConnectionConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete connection “{name}”? Its active rename preview will also be cleared.'**
  String deleteConnectionConfirmation(String name);

  /// No description provided for @connectionNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a connection name'**
  String get connectionNameRequired;

  /// No description provided for @connectionMissing.
  ///
  /// In en, this message translates to:
  /// **'The connection no longer exists'**
  String get connectionMissing;

  /// No description provided for @waitForCurrentOperation.
  ///
  /// In en, this message translates to:
  /// **'Wait for the current operation to finish'**
  String get waitForCurrentOperation;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @aiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible API base URL'**
  String get aiBaseUrl;

  /// No description provided for @modelName.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get modelName;

  /// No description provided for @fetchModels.
  ///
  /// In en, this message translates to:
  /// **'Fetch models'**
  String get fetchModels;

  /// No description provided for @selectModel.
  ///
  /// In en, this message translates to:
  /// **'Select model'**
  String get selectModel;

  /// No description provided for @searchModels.
  ///
  /// In en, this message translates to:
  /// **'Search models'**
  String get searchModels;

  /// No description provided for @noMatchingModels.
  ///
  /// In en, this message translates to:
  /// **'No matching models found'**
  String get noMatchingModels;

  /// No description provided for @noModelsAvailable.
  ///
  /// In en, this message translates to:
  /// **'The service returned no available models. You can still enter a model name manually.'**
  String get noModelsAvailable;

  /// No description provided for @fetchModelsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch models: {error}'**
  String fetchModelsFailed(Object error);

  /// No description provided for @showApiKey.
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get showApiKey;

  /// No description provided for @hideApiKey.
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get hideApiKey;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @testWebdav.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get testWebdav;

  /// No description provided for @testAi.
  ///
  /// In en, this message translates to:
  /// **'Test AI'**
  String get testAi;

  /// No description provided for @testTmdb.
  ///
  /// In en, this message translates to:
  /// **'Test TMDB'**
  String get testTmdb;

  /// No description provided for @saveConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Save configuration'**
  String get saveConfiguration;

  /// No description provided for @configurationSaved.
  ///
  /// In en, this message translates to:
  /// **'Configuration saved'**
  String get configurationSaved;

  /// No description provided for @httpProxy.
  ///
  /// In en, this message translates to:
  /// **'HTTP proxy'**
  String get httpProxy;

  /// No description provided for @proxyMode.
  ///
  /// In en, this message translates to:
  /// **'Proxy mode'**
  String get proxyMode;

  /// No description provided for @directConnection.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get directConnection;

  /// No description provided for @systemProxyMode.
  ///
  /// In en, this message translates to:
  /// **'System proxy'**
  String get systemProxyMode;

  /// No description provided for @manualProxyMode.
  ///
  /// In en, this message translates to:
  /// **'Manual proxy'**
  String get manualProxyMode;

  /// No description provided for @proxyAddress.
  ///
  /// In en, this message translates to:
  /// **'Proxy URL (http://host:port)'**
  String get proxyAddress;

  /// No description provided for @proxyAi.
  ///
  /// In en, this message translates to:
  /// **'Use proxy for AI'**
  String get proxyAi;

  /// No description provided for @proxyTmdb.
  ///
  /// In en, this message translates to:
  /// **'Use proxy for TMDB'**
  String get proxyTmdb;

  /// No description provided for @proxyWebdav.
  ///
  /// In en, this message translates to:
  /// **'Use proxy for WebDAV'**
  String get proxyWebdav;

  /// No description provided for @appAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get appAbout;

  /// No description provided for @misansLicense.
  ///
  /// In en, this message translates to:
  /// **'MiSans font license'**
  String get misansLicense;

  /// No description provided for @tmdbDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get tmdbDisclaimer;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String saveFailed(String error);

  /// No description provided for @connectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed: {error}'**
  String connectionFailed(String error);

  /// No description provided for @configurationLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load configuration: {error}'**
  String configurationLoadFailed(String error);

  /// No description provided for @connectionSucceeded.
  ///
  /// In en, this message translates to:
  /// **'Connected · {route}'**
  String connectionSucceeded(String route);

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @noticeError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get noticeError;

  /// No description provided for @favoriteSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save favorites. Please try again.'**
  String get favoriteSaveFailed;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @favoritesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load favorites'**
  String get favoritesLoadFailed;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorite directories'**
  String get noFavorites;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite {path}'**
  String removeFavorite(String path);

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @analyzeDirectory.
  ///
  /// In en, this message translates to:
  /// **'Send this directory to AI for analysis?'**
  String get analyzeDirectory;

  /// No description provided for @analyzeDirectoryDetail.
  ///
  /// In en, this message translates to:
  /// **'Paths and file names in the selected directory and its immediate subfolders will be sent to your configured AI service. File contents will not be uploaded.'**
  String get analyzeDirectoryDetail;

  /// No description provided for @startAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Start analysis'**
  String get startAnalysis;

  /// No description provided for @executeRenames.
  ///
  /// In en, this message translates to:
  /// **'Execute selected renames?'**
  String get executeRenames;

  /// No description provided for @executeRenamesDetail.
  ///
  /// In en, this message translates to:
  /// **'Files will be renamed as previewed. Files in subfolders will move into the selected directory; original subfolders remain. Execution stops on failure and never overwrites existing files.'**
  String get executeRenamesDetail;

  /// No description provided for @startExecution.
  ///
  /// In en, this message translates to:
  /// **'Start execution'**
  String get startExecution;

  /// No description provided for @configureConnection.
  ///
  /// In en, this message translates to:
  /// **'Configure connection'**
  String get configureConnection;

  /// No description provided for @noConnectionConfigured.
  ///
  /// In en, this message translates to:
  /// **'No NAS connection configured'**
  String get noConnectionConfigured;

  /// No description provided for @executionSafety.
  ///
  /// In en, this message translates to:
  /// **'Rename one by one, stop on failure, and never overwrite existing files.'**
  String get executionSafety;

  /// No description provided for @confirmAndExecute.
  ///
  /// In en, this message translates to:
  /// **'Confirm and execute'**
  String get confirmAndExecute;

  /// No description provided for @organizeDirectory.
  ///
  /// In en, this message translates to:
  /// **'Organize this directory'**
  String get organizeDirectory;

  /// No description provided for @parentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Parent directory'**
  String get parentDirectory;

  /// No description provided for @refreshDirectory.
  ///
  /// In en, this message translates to:
  /// **'Refresh directory'**
  String get refreshDirectory;

  /// No description provided for @unfavoriteDirectory.
  ///
  /// In en, this message translates to:
  /// **'Unfavorite current directory'**
  String get unfavoriteDirectory;

  /// No description provided for @favoriteDirectory.
  ///
  /// In en, this message translates to:
  /// **'Favorite current directory'**
  String get favoriteDirectory;

  /// No description provided for @nasDirectory.
  ///
  /// In en, this message translates to:
  /// **'Directory selection'**
  String get nasDirectory;

  /// No description provided for @organizingRequirements.
  ///
  /// In en, this message translates to:
  /// **'Organizing requirements'**
  String get organizingRequirements;

  /// No description provided for @renamePreview.
  ///
  /// In en, this message translates to:
  /// **'Rename preview'**
  String get renamePreview;

  /// No description provided for @renaming.
  ///
  /// In en, this message translates to:
  /// **'Renaming files'**
  String get renaming;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing…'**
  String get processing;

  /// No description provided for @rootDirectory.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get rootDirectory;

  /// No description provided for @directoryCounts.
  ///
  /// In en, this message translates to:
  /// **'{folders} folders · {files} files'**
  String directoryCounts(int folders, int files);

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connectNas.
  ///
  /// In en, this message translates to:
  /// **'Connect NAS'**
  String get connectNas;

  /// No description provided for @filterByName.
  ///
  /// In en, this message translates to:
  /// **'Search files or folders'**
  String get filterByName;

  /// No description provided for @browseNasHint.
  ///
  /// In en, this message translates to:
  /// **'Not connected to NAS'**
  String get browseNasHint;

  /// No description provided for @directoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'This directory is empty'**
  String get directoryEmpty;

  /// No description provided for @noNameMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching files or folders found'**
  String get noNameMatches;

  /// No description provided for @openSeriesDirectory.
  ///
  /// In en, this message translates to:
  /// **'Select a media directory first'**
  String get openSeriesDirectory;

  /// No description provided for @openNonemptyDirectory.
  ///
  /// In en, this message translates to:
  /// **'No files to organize in this directory'**
  String get openNonemptyDirectory;

  /// No description provided for @selectDirectory.
  ///
  /// In en, this message translates to:
  /// **'Select directory'**
  String get selectDirectory;

  /// No description provided for @selectCurrentDirectory.
  ///
  /// In en, this message translates to:
  /// **'Select this directory'**
  String get selectCurrentDirectory;

  /// No description provided for @noSubdirectories.
  ///
  /// In en, this message translates to:
  /// **'No subdirectories'**
  String get noSubdirectories;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @aiSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI organizing suggestions'**
  String get aiSuggestions;

  /// No description provided for @optionalRequirements.
  ///
  /// In en, this message translates to:
  /// **'Organizing requirements (optional)'**
  String get optionalRequirements;

  /// No description provided for @requirementsHint.
  ///
  /// In en, this message translates to:
  /// **'Title, year, season, or naming requirements'**
  String get requirementsHint;

  /// No description provided for @generateSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Generate rename suggestions'**
  String get generateSuggestions;

  /// No description provided for @viewRenamePreview.
  ///
  /// In en, this message translates to:
  /// **'View rename preview'**
  String get viewRenamePreview;

  /// No description provided for @noPendingChanges.
  ///
  /// In en, this message translates to:
  /// **'No pending changes'**
  String get noPendingChanges;

  /// No description provided for @backToRequirements.
  ///
  /// In en, this message translates to:
  /// **'Back to requirements'**
  String get backToRequirements;

  /// No description provided for @backToNasDirectory.
  ///
  /// In en, this message translates to:
  /// **'Back to directory selection'**
  String get backToNasDirectory;

  /// No description provided for @selectedChanges.
  ///
  /// In en, this message translates to:
  /// **'{selected} / {total} selected · {changes} changes'**
  String selectedChanges(int selected, int total, int changes);

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @cannotExecute.
  ///
  /// In en, this message translates to:
  /// **'Cannot execute yet'**
  String get cannotExecute;

  /// No description provided for @inputTokens.
  ///
  /// In en, this message translates to:
  /// **'Input tokens'**
  String get inputTokens;

  /// No description provided for @outputTokens.
  ///
  /// In en, this message translates to:
  /// **'Output tokens'**
  String get outputTokens;

  /// No description provided for @averageTps.
  ///
  /// In en, this message translates to:
  /// **'Average TPS'**
  String get averageTps;

  /// No description provided for @estimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get estimatedCost;

  /// No description provided for @analysisUsage.
  ///
  /// In en, this message translates to:
  /// **'AI analysis usage'**
  String get analysisUsage;

  /// No description provided for @folder.
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// No description provided for @openEntry.
  ///
  /// In en, this message translates to:
  /// **'Open {name}'**
  String openEntry(String name);

  /// No description provided for @pendingRenameShort.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pendingRenameShort;

  /// No description provided for @pendingRename.
  ///
  /// In en, this message translates to:
  /// **'Pending rename'**
  String get pendingRename;

  /// No description provided for @unchanged.
  ///
  /// In en, this message translates to:
  /// **'Unchanged'**
  String get unchanged;

  /// No description provided for @newFileName.
  ///
  /// In en, this message translates to:
  /// **'New file name'**
  String get newFileName;

  /// No description provided for @fileExtension.
  ///
  /// In en, this message translates to:
  /// **'Extension'**
  String get fileExtension;

  /// No description provided for @renameEntry.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameEntry;

  /// No description provided for @entryActions.
  ///
  /// In en, this message translates to:
  /// **'More actions for {name}'**
  String entryActions(String name);

  /// No description provided for @usageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load AI usage'**
  String get usageLoadFailed;

  /// No description provided for @analysisCount.
  ///
  /// In en, this message translates to:
  /// **'Analyses'**
  String get analysisCount;

  /// No description provided for @modelRequests.
  ///
  /// In en, this message translates to:
  /// **'Model requests'**
  String get modelRequests;

  /// No description provided for @totalInputTokens.
  ///
  /// In en, this message translates to:
  /// **'Total input tokens'**
  String get totalInputTokens;

  /// No description provided for @totalOutputTokens.
  ///
  /// In en, this message translates to:
  /// **'Total output tokens'**
  String get totalOutputTokens;

  /// No description provided for @totalEstimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated total cost (USD)'**
  String get totalEstimatedCost;

  /// No description provided for @analysisHistory.
  ///
  /// In en, this message translates to:
  /// **'Analysis history'**
  String get analysisHistory;

  /// No description provided for @usageWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get usageWeek;

  /// No description provided for @usageMonth.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get usageMonth;

  /// No description provided for @usageStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get usageStatus;

  /// No description provided for @usageAverageCost.
  ///
  /// In en, this message translates to:
  /// **'Average cost / priced analysis'**
  String get usageAverageCost;

  /// No description provided for @usageRequestsPerAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Requests / analysis'**
  String get usageRequestsPerAnalysis;

  /// No description provided for @usageCachedTokens.
  ///
  /// In en, this message translates to:
  /// **'Cached input tokens'**
  String get usageCachedTokens;

  /// No description provided for @usageCacheRate.
  ///
  /// In en, this message translates to:
  /// **'Cache hit rate'**
  String get usageCacheRate;

  /// No description provided for @usageModelPerformance.
  ///
  /// In en, this message translates to:
  /// **'Model performance'**
  String get usageModelPerformance;

  /// No description provided for @usageAverageRequestTime.
  ///
  /// In en, this message translates to:
  /// **'Average request time'**
  String get usageAverageRequestTime;

  /// No description provided for @usageModelTime.
  ///
  /// In en, this message translates to:
  /// **'Model request time'**
  String get usageModelTime;

  /// No description provided for @usageTrend.
  ///
  /// In en, this message translates to:
  /// **'Usage trend'**
  String get usageTrend;

  /// No description provided for @usageModels.
  ///
  /// In en, this message translates to:
  /// **'Model breakdown'**
  String get usageModels;

  /// No description provided for @usageTokens.
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get usageTokens;

  /// No description provided for @usageDirectorySearch.
  ///
  /// In en, this message translates to:
  /// **'Search directories'**
  String get usageDirectorySearch;

  /// No description provided for @usageNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get usageNewest;

  /// No description provided for @usageHighestCost.
  ///
  /// In en, this message translates to:
  /// **'Highest cost first'**
  String get usageHighestCost;

  /// No description provided for @usageLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get usageLoadMore;

  /// No description provided for @usageNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching usage records found'**
  String get usageNoMatches;

  /// No description provided for @usagePriceSource.
  ///
  /// In en, this message translates to:
  /// **'Price source'**
  String get usagePriceSource;

  /// No description provided for @usageTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get usageTime;

  /// No description provided for @usageRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh usage'**
  String get usageRefresh;

  /// No description provided for @incompleteUsageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} with incomplete usage'**
  String incompleteUsageCount(int count);

  /// No description provided for @unknownCostCount.
  ///
  /// In en, this message translates to:
  /// **'{count} with unknown cost'**
  String unknownCostCount(int count);

  /// No description provided for @noAiUsage.
  ///
  /// In en, this message translates to:
  /// **'No AI usage records yet'**
  String get noAiUsage;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @usageInput.
  ///
  /// In en, this message translates to:
  /// **'Input {tokens} tokens'**
  String usageInput(String tokens);

  /// No description provided for @usageOutput.
  ///
  /// In en, this message translates to:
  /// **'Output {tokens} tokens'**
  String usageOutput(String tokens);

  /// No description provided for @unknownCost.
  ///
  /// In en, this message translates to:
  /// **'Cost —'**
  String get unknownCost;

  /// No description provided for @modelRequestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} model requests'**
  String modelRequestCount(int count);

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load history: {error}'**
  String historyLoadFailed(String error);

  /// No description provided for @noExecutionHistory.
  ///
  /// In en, this message translates to:
  /// **'No execution history yet'**
  String get noExecutionHistory;

  /// No description provided for @historyFileServer.
  ///
  /// In en, this message translates to:
  /// **'File server: {server}'**
  String historyFileServer(String server);

  /// No description provided for @unknownHistoryFileServer.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get unknownHistoryFileServer;

  /// No description provided for @operationCount.
  ///
  /// In en, this message translates to:
  /// **'{count} operations'**
  String operationCount(int count);

  /// No description provided for @otherRecords.
  ///
  /// In en, this message translates to:
  /// **'Other records'**
  String get otherRecords;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @initiated.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get initiated;

  /// No description provided for @collapseHistory.
  ///
  /// In en, this message translates to:
  /// **'Collapse record details'**
  String get collapseHistory;

  /// No description provided for @expandHistory.
  ///
  /// In en, this message translates to:
  /// **'Expand record details'**
  String get expandHistory;

  /// No description provided for @startedAtTime.
  ///
  /// In en, this message translates to:
  /// **'Started at {time}'**
  String startedAtTime(String time);

  /// No description provided for @renameAction.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameAction;

  /// No description provided for @moveAction.
  ///
  /// In en, this message translates to:
  /// **'Move / Rename'**
  String get moveAction;

  /// No description provided for @moveOnlyAction.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveOnlyAction;

  /// No description provided for @moveAndRenameAction.
  ///
  /// In en, this message translates to:
  /// **'Move and rename'**
  String get moveAndRenameAction;

  /// No description provided for @uploadAction.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get uploadAction;

  /// No description provided for @createDirectory.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get createDirectory;

  /// No description provided for @operationRecord.
  ///
  /// In en, this message translates to:
  /// **'Operation record'**
  String get operationRecord;

  /// No description provided for @invalidDirectoryPath.
  ///
  /// In en, this message translates to:
  /// **'Invalid directory path'**
  String get invalidDirectoryPath;

  /// No description provided for @favoriteOutsideRoot.
  ///
  /// In en, this message translates to:
  /// **'The favorite directory is outside the file server root'**
  String get favoriteOutsideRoot;

  /// No description provided for @webdavUrlParameters.
  ///
  /// In en, this message translates to:
  /// **'The WebDAV URL cannot contain query parameters'**
  String get webdavUrlParameters;

  /// No description provided for @pathOutsideConnection.
  ///
  /// In en, this message translates to:
  /// **'The path is outside the WebDAV connection directory'**
  String get pathOutsideConnection;

  /// No description provided for @invalidWebdavProperties.
  ///
  /// In en, this message translates to:
  /// **'WebDAV did not return valid file properties'**
  String get invalidWebdavProperties;

  /// No description provided for @unknownFileStatus.
  ///
  /// In en, this message translates to:
  /// **'Could not determine file status. Check WebDAV permissions'**
  String get unknownFileStatus;

  /// No description provided for @moveUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Move was not confirmed. Refresh the directory to verify'**
  String get moveUnconfirmed;

  /// No description provided for @directoryCreationUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Directory creation was not confirmed'**
  String get directoryCreationUnconfirmed;

  /// No description provided for @deleteUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Deletion was not confirmed. Refresh the directory to verify'**
  String get deleteUnconfirmed;

  /// No description provided for @uploadUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Upload was not confirmed. Refresh the directory to verify'**
  String get uploadUnconfirmed;

  /// No description provided for @absoluteFileServerPathRequired.
  ///
  /// In en, this message translates to:
  /// **'File server paths must be absolute'**
  String get absoluteFileServerPathRequired;

  /// No description provided for @unsafeFileServerPath.
  ///
  /// In en, this message translates to:
  /// **'The file server path contains unsafe characters'**
  String get unsafeFileServerPath;

  /// No description provided for @networkClientClosed.
  ///
  /// In en, this message translates to:
  /// **'Network client is closed'**
  String get networkClientClosed;

  /// No description provided for @systemProxyTimeout.
  ///
  /// In en, this message translates to:
  /// **'Reading the system proxy timed out'**
  String get systemProxyTimeout;

  /// No description provided for @invalidSystemProxy.
  ///
  /// In en, this message translates to:
  /// **'The system proxy returned no valid configuration'**
  String get invalidSystemProxy;

  /// No description provided for @systemProxyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Reading the system proxy is not supported on this platform'**
  String get systemProxyUnsupported;

  /// No description provided for @systemProxyReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the system proxy'**
  String get systemProxyReadFailed;

  /// No description provided for @environmentProxyUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Environment proxies must be unauthenticated HTTP proxies'**
  String get environmentProxyUnsupported;

  /// No description provided for @systemProxyTypeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The system proxy type is unsupported. Only unauthenticated HTTP proxies are supported'**
  String get systemProxyTypeUnsupported;

  /// No description provided for @databaseClosed.
  ///
  /// In en, this message translates to:
  /// **'Database is closed'**
  String get databaseClosed;

  /// No description provided for @databaseVersionTooNew.
  ///
  /// In en, this message translates to:
  /// **'The database version is too new'**
  String get databaseVersionTooNew;

  /// No description provided for @targetFileExists.
  ///
  /// In en, this message translates to:
  /// **'The target file already exists'**
  String get targetFileExists;

  /// No description provided for @queryingMetadata.
  ///
  /// In en, this message translates to:
  /// **'Looking up movie and series metadata…'**
  String get queryingMetadata;

  /// No description provided for @suggestionsGenerated.
  ///
  /// In en, this message translates to:
  /// **'Suggestions generated'**
  String get suggestionsGenerated;

  /// No description provided for @noReliableSuggestions.
  ///
  /// In en, this message translates to:
  /// **'No reliable rename suggestions found. Add a movie title and year or a series name and season, then try again.'**
  String get noReliableSuggestions;

  /// No description provided for @usageSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save AI usage'**
  String get usageSaveFailed;

  /// No description provided for @operationCompleted.
  ///
  /// In en, this message translates to:
  /// **'Operation completed'**
  String get operationCompleted;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @downloadCompleted.
  ///
  /// In en, this message translates to:
  /// **'Download complete'**
  String get downloadCompleted;

  /// No description provided for @preparingExecution.
  ///
  /// In en, this message translates to:
  /// **'Preparing execution'**
  String get preparingExecution;

  /// No description provided for @directoryReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read directory: {error}'**
  String directoryReadFailed(String error);

  /// No description provided for @suggestionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate suggestions: {error}'**
  String suggestionsFailed(String error);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailed(String error);

  /// No description provided for @fileOperationStopped.
  ///
  /// In en, this message translates to:
  /// **'File operation stopped: {error}; refresh the directory to verify the results'**
  String fileOperationStopped(String error);

  /// No description provided for @executionStopped.
  ///
  /// In en, this message translates to:
  /// **'Execution stopped: {error}; refresh the directory to verify the results'**
  String executionStopped(String error);

  /// No description provided for @remainingExecutionStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped: {error}. Verify the results before confirming the remaining changes'**
  String remainingExecutionStopped(String error);

  /// No description provided for @completedItemCount.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} items'**
  String completedItemCount(int count);

  /// No description provided for @aiAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'AI analysis ({count}/8)'**
  String aiAnalyzing(int count);

  /// No description provided for @queryingTool.
  ///
  /// In en, this message translates to:
  /// **'Querying: {name}'**
  String queryingTool(String name);

  /// No description provided for @matchEvidence.
  ///
  /// In en, this message translates to:
  /// **'Match: season {season}, episode {episode} · {title}\nTMDB {id}'**
  String matchEvidence(String season, String episode, String title, String id);

  /// No description provided for @authenticationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed or access denied (HTTP {code})'**
  String authenticationFailed(String code);

  /// No description provided for @proxyAuthenticationUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The proxy requires authentication. Only unauthenticated HTTP proxies are supported'**
  String get proxyAuthenticationUnsupported;

  /// No description provided for @remoteFileChanged.
  ///
  /// In en, this message translates to:
  /// **'The file changed or the target exists. Refresh the directory to verify'**
  String get remoteFileChanged;

  /// No description provided for @rateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please try again later'**
  String get rateLimited;

  /// No description provided for @networkConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed or timed out. Check the service URL and HTTP proxy'**
  String get networkConnectionFailed;

  /// No description provided for @httpStatusError.
  ///
  /// In en, this message translates to:
  /// **'The service returned HTTP {code}'**
  String httpStatusError(String code);

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed. Please try again'**
  String get operationFailed;

  /// No description provided for @invalidServiceUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid HTTPS URL (WebDAV also supports HTTP)'**
  String get invalidServiceUrl;

  /// No description provided for @invalidProxyUrl.
  ///
  /// In en, this message translates to:
  /// **'Proxy URL must use http://host:port'**
  String get invalidProxyUrl;

  /// No description provided for @proxyUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a proxy URL'**
  String get proxyUrlRequired;

  /// No description provided for @invalidAiModels.
  ///
  /// In en, this message translates to:
  /// **'AI /models did not return valid JSON'**
  String get invalidAiModels;

  /// No description provided for @aiClientClosed.
  ///
  /// In en, this message translates to:
  /// **'AI client is closed'**
  String get aiClientClosed;

  /// No description provided for @aiAlreadyRunning.
  ///
  /// In en, this message translates to:
  /// **'AI analysis is already running'**
  String get aiAlreadyRunning;

  /// No description provided for @modelNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an AI model name'**
  String get modelNameRequired;

  /// No description provided for @tooManyFiles.
  ///
  /// In en, this message translates to:
  /// **'This directory contains more than 500 files. Select a smaller directory'**
  String get tooManyFiles;

  /// No description provided for @aiCallLimit.
  ///
  /// In en, this message translates to:
  /// **'AI tool call limit exceeded'**
  String get aiCallLimit;

  /// No description provided for @invalidAiSuggestions.
  ///
  /// In en, this message translates to:
  /// **'AI returned no valid suggestions or reached its execution limit'**
  String get invalidAiSuggestions;

  /// No description provided for @missingTmdbEvidence.
  ///
  /// In en, this message translates to:
  /// **'AI suggestions lack valid TMDB episode evidence. Please try again'**
  String get missingTmdbEvidence;

  /// No description provided for @tmdbTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Configure a TMDB token'**
  String get tmdbTokenRequired;

  /// No description provided for @invalidMovieQuery.
  ///
  /// In en, this message translates to:
  /// **'Invalid movie query'**
  String get invalidMovieQuery;

  /// No description provided for @invalidMovieId.
  ///
  /// In en, this message translates to:
  /// **'Invalid movie ID'**
  String get invalidMovieId;

  /// No description provided for @invalidMovieDetails.
  ///
  /// In en, this message translates to:
  /// **'Invalid TMDB movie details'**
  String get invalidMovieDetails;

  /// No description provided for @invalidMediaType.
  ///
  /// In en, this message translates to:
  /// **'The AI suggestion has an invalid media type. Try again'**
  String get invalidMediaType;

  /// No description provided for @missingMovieEvidence.
  ///
  /// In en, this message translates to:
  /// **'The AI suggestion has no verified TMDB movie evidence. Try again'**
  String get missingMovieEvidence;

  /// No description provided for @movieMatchEvidence.
  ///
  /// In en, this message translates to:
  /// **'Movie match: {title} · {date}\nTMDB {id}'**
  String movieMatchEvidence(String title, String date, String id);

  /// No description provided for @subtitleRenamedWithVideo.
  ///
  /// In en, this message translates to:
  /// **'Rename with video · {name}'**
  String subtitleRenamedWithVideo(String name);

  /// No description provided for @invalidSeriesQuery.
  ///
  /// In en, this message translates to:
  /// **'Invalid series query'**
  String get invalidSeriesQuery;

  /// No description provided for @invalidSeasonNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid series or season number'**
  String get invalidSeasonNumber;

  /// No description provided for @duplicateSource.
  ///
  /// In en, this message translates to:
  /// **'The same source file appears more than once'**
  String get duplicateSource;

  /// No description provided for @sourceAttributesChanged.
  ///
  /// In en, this message translates to:
  /// **'Source file attributes changed. Generate suggestions again'**
  String get sourceAttributesChanged;

  /// No description provided for @targetConflict.
  ///
  /// In en, this message translates to:
  /// **'The target conflicts with another pending file'**
  String get targetConflict;

  /// No description provided for @taskAlreadyRunning.
  ///
  /// In en, this message translates to:
  /// **'An organizing task is already running'**
  String get taskAlreadyRunning;

  /// No description provided for @sourceMissing.
  ///
  /// In en, this message translates to:
  /// **'The source file no longer exists'**
  String get sourceMissing;

  /// No description provided for @sourceChanged.
  ///
  /// In en, this message translates to:
  /// **'Source file attributes changed'**
  String get sourceChanged;

  /// No description provided for @targetExists.
  ///
  /// In en, this message translates to:
  /// **'The target already exists'**
  String get targetExists;

  /// No description provided for @rootModificationForbidden.
  ///
  /// In en, this message translates to:
  /// **'Cannot modify the file server root directory'**
  String get rootModificationForbidden;

  /// No description provided for @moveIntoSelfForbidden.
  ///
  /// In en, this message translates to:
  /// **'Cannot move a directory inside itself'**
  String get moveIntoSelfForbidden;

  /// No description provided for @unsupportedFileOperation.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file operation'**
  String get unsupportedFileOperation;

  /// No description provided for @invalidFileNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Invalid file name: the name cannot be empty'**
  String get invalidFileNameEmpty;

  /// No description provided for @invalidFileNameControl.
  ///
  /// In en, this message translates to:
  /// **'Invalid file name: control characters are not allowed'**
  String get invalidFileNameControl;

  /// No description provided for @invalidFileNameEnding.
  ///
  /// In en, this message translates to:
  /// **'Invalid file name: cannot end with a space or period'**
  String get invalidFileNameEnding;

  /// No description provided for @invalidFileNameCharacters.
  ///
  /// In en, this message translates to:
  /// **'The file name contains invalid characters'**
  String get invalidFileNameCharacters;

  /// No description provided for @sourcePathChanged.
  ///
  /// In en, this message translates to:
  /// **'Source file changed: {path}'**
  String sourcePathChanged(String path);

  /// No description provided for @extensionRequired.
  ///
  /// In en, this message translates to:
  /// **'Keep the original extension: {extension}'**
  String extensionRequired(String extension);

  /// No description provided for @duplicateTargetName.
  ///
  /// In en, this message translates to:
  /// **'Duplicate target file name: {name}'**
  String duplicateTargetName(String name);

  /// No description provided for @targetNameExists.
  ///
  /// In en, this message translates to:
  /// **'Target already exists: {name}'**
  String targetNameExists(String name);

  /// No description provided for @invalidFileNameReserved.
  ///
  /// In en, this message translates to:
  /// **'Invalid file name: “{name}” is not allowed'**
  String invalidFileNameReserved(String name);

  /// No description provided for @invalidFileNameReplace.
  ///
  /// In en, this message translates to:
  /// **'Invalid file name: replace “{character}” with “{replacement}” or “-”'**
  String invalidFileNameReplace(String character, String replacement);

  /// No description provided for @compactSidebar.
  ///
  /// In en, this message translates to:
  /// **'Compact sidebar'**
  String get compactSidebar;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About this template'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @openSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Third-party notices'**
  String get openSourceLicenses;

  /// No description provided for @fonts.
  ///
  /// In en, this message translates to:
  /// **'Font notice'**
  String get fonts;

  /// No description provided for @fontNotice.
  ///
  /// In en, this message translates to:
  /// **'This app uses the MiSans font. © Xiaomi Technology Co., Ltd. Used under the MiSans Font Intellectual Property License Agreement.'**
  String get fontNotice;

  /// No description provided for @runtimeEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Runtime environment'**
  String get runtimeEnvironment;

  /// No description provided for @operatingSystem.
  ///
  /// In en, this message translates to:
  /// **'Operating system'**
  String get operatingSystem;

  /// No description provided for @systemVersion.
  ///
  /// In en, this message translates to:
  /// **'System version'**
  String get systemVersion;

  /// No description provided for @dartVersion.
  ///
  /// In en, this message translates to:
  /// **'Dart version'**
  String get dartVersion;

  /// No description provided for @buildMode.
  ///
  /// In en, this message translates to:
  /// **'Build mode'**
  String get buildMode;

  /// No description provided for @buildModeDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get buildModeDebug;

  /// No description provided for @buildModeProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get buildModeProfile;

  /// No description provided for @buildModeRelease.
  ///
  /// In en, this message translates to:
  /// **'Release'**
  String get buildModeRelease;

  /// No description provided for @processorCount.
  ///
  /// In en, this message translates to:
  /// **'Logical processors'**
  String get processorCount;

  /// No description provided for @windowSize.
  ///
  /// In en, this message translates to:
  /// **'Window size (logical pixels)'**
  String get windowSize;

  /// No description provided for @devicePixelRatio.
  ///
  /// In en, this message translates to:
  /// **'Device pixel ratio'**
  String get devicePixelRatio;

  /// No description provided for @systemLocale.
  ///
  /// In en, this message translates to:
  /// **'System locale'**
  String get systemLocale;

  /// No description provided for @appLocale.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLocale;

  /// No description provided for @openDocs.
  ///
  /// In en, this message translates to:
  /// **'Forui documentation'**
  String get openDocs;

  /// No description provided for @linkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get linkError;

  /// No description provided for @networkDemo.
  ///
  /// In en, this message translates to:
  /// **'Network playground'**
  String get networkDemo;

  /// No description provided for @mockMode.
  ///
  /// In en, this message translates to:
  /// **'Offline mock'**
  String get mockMode;

  /// No description provided for @liveMode.
  ///
  /// In en, this message translates to:
  /// **'Live API'**
  String get liveMode;

  /// No description provided for @empty.
  ///
  /// In en, this message translates to:
  /// **'Empty'**
  String get empty;

  /// No description provided for @timeout.
  ///
  /// In en, this message translates to:
  /// **'Timeout'**
  String get timeout;

  /// No description provided for @serverFailure.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get serverFailure;

  /// No description provided for @reload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get reload;

  /// No description provided for @emptyNetwork.
  ///
  /// In en, this message translates to:
  /// **'The request succeeded with no items.'**
  String get emptyNetwork;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @network.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get network;

  /// No description provided for @minimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get minimize;

  /// No description provided for @maximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get maximize;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFound;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to overview'**
  String get goHome;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme color'**
  String get themeColor;

  /// No description provided for @radiusScale.
  ///
  /// In en, this message translates to:
  /// **'Corner radius scale'**
  String get radiusScale;

  /// No description provided for @colorNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get colorNeutral;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get colorViolet;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get colorRose;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @searchLogs.
  ///
  /// In en, this message translates to:
  /// **'Search logs'**
  String get searchLogs;

  /// No description provided for @pauseLogs.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLogs;

  /// No description provided for @resumeLogs.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeLogs;

  /// No description provided for @autoScrollLogs.
  ///
  /// In en, this message translates to:
  /// **'Auto-scroll'**
  String get autoScrollLogs;

  /// No description provided for @copyVisibleLogs.
  ///
  /// In en, this message translates to:
  /// **'Copy results'**
  String get copyVisibleLogs;

  /// No description provided for @copyLogEntry.
  ///
  /// In en, this message translates to:
  /// **'Copy log entry'**
  String get copyLogEntry;

  /// No description provided for @clearLogView.
  ///
  /// In en, this message translates to:
  /// **'Clear view'**
  String get clearLogView;

  /// No description provided for @noLiveLogs.
  ///
  /// In en, this message translates to:
  /// **'No logs to display'**
  String get noLiveLogs;

  /// No description provided for @noMatchingLogs.
  ///
  /// In en, this message translates to:
  /// **'No matching logs found'**
  String get noMatchingLogs;

  /// No description provided for @logCopyError.
  ///
  /// In en, this message translates to:
  /// **'Could not copy logs. Please try again.'**
  String get logCopyError;

  /// No description provided for @logEntryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry} other{{count} entries}}'**
  String logEntryCount(int count);

  /// No description provided for @exportLogs.
  ///
  /// In en, this message translates to:
  /// **'Export logs'**
  String get exportLogs;

  /// No description provided for @exportingLogs.
  ///
  /// In en, this message translates to:
  /// **'Exporting logs…'**
  String get exportingLogs;

  /// No description provided for @noLogsToExport.
  ///
  /// In en, this message translates to:
  /// **'No logs available to export.'**
  String get noLogsToExport;

  /// No description provided for @logsExported.
  ///
  /// In en, this message translates to:
  /// **'Log archive saved.'**
  String get logsExported;

  /// No description provided for @logsShared.
  ///
  /// In en, this message translates to:
  /// **'Log archive shared.'**
  String get logsShared;

  /// No description provided for @logShareOpened.
  ///
  /// In en, this message translates to:
  /// **'Log sharing opened. Complete the export in the system share sheet.'**
  String get logShareOpened;

  /// No description provided for @logExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export logs. Check available storage and try again.'**
  String get logExportError;

  /// No description provided for @assistantTab.
  ///
  /// In en, this message translates to:
  /// **'Assistant'**
  String get assistantTab;

  /// No description provided for @filesTab.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get filesTab;

  /// No description provided for @assistantInputHint.
  ///
  /// In en, this message translates to:
  /// **'Describe how to organize'**
  String get assistantInputHint;

  /// No description provided for @assistantSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get assistantSend;

  /// No description provided for @assistantStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get assistantStop;

  /// No description provided for @assistantNewConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get assistantNewConversation;

  /// No description provided for @assistantEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'How should this directory be organized?'**
  String get assistantEmptyTitle;

  /// No description provided for @assistantPromptOrganize.
  ///
  /// In en, this message translates to:
  /// **'Identify and organize this directory'**
  String get assistantPromptOrganize;

  /// No description provided for @assistantPromptSeriesOnly.
  ///
  /// In en, this message translates to:
  /// **'Only organize series and skip movies'**
  String get assistantPromptSeriesOnly;

  /// No description provided for @assistantPromptMoviesOnly.
  ///
  /// In en, this message translates to:
  /// **'Only organize movies and skip series'**
  String get assistantPromptMoviesOnly;

  /// No description provided for @activityScan.
  ///
  /// In en, this message translates to:
  /// **'Read directory'**
  String get activityScan;

  /// No description provided for @activityModel.
  ///
  /// In en, this message translates to:
  /// **'AI analysis · round {round}'**
  String activityModel(int round);

  /// No description provided for @activitySearchMovie.
  ///
  /// In en, this message translates to:
  /// **'Search movies for \"{query}\"'**
  String activitySearchMovie(String query);

  /// No description provided for @activitySearchMovieYear.
  ///
  /// In en, this message translates to:
  /// **'Search movies for \"{query}\" · {year}'**
  String activitySearchMovieYear(String query, int year);

  /// No description provided for @activitySearchTv.
  ///
  /// In en, this message translates to:
  /// **'Search series for \"{query}\"'**
  String activitySearchTv(String query);

  /// No description provided for @activityGetMovie.
  ///
  /// In en, this message translates to:
  /// **'Verify movie details'**
  String get activityGetMovie;

  /// No description provided for @activityMovieVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify movie \"{title}\"'**
  String activityMovieVerified(String title);

  /// No description provided for @activitySeason.
  ///
  /// In en, this message translates to:
  /// **'Load season {season}'**
  String activitySeason(int season);

  /// No description provided for @activitySeasonOf.
  ///
  /// In en, this message translates to:
  /// **'Load \"{title}\" season {season}'**
  String activitySeasonOf(String title, int season);

  /// No description provided for @activityListDirectory.
  ///
  /// In en, this message translates to:
  /// **'Review directory listing'**
  String get activityListDirectory;

  /// No description provided for @activityEntries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String activityEntries(int count);

  /// No description provided for @activityCandidates.
  ///
  /// In en, this message translates to:
  /// **'{count} candidates'**
  String activityCandidates(int count);

  /// No description provided for @activityEpisodes.
  ///
  /// In en, this message translates to:
  /// **'{count} episodes'**
  String activityEpisodes(int count);

  /// No description provided for @activityStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get activityStopped;

  /// No description provided for @runWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get runWorking;

  /// No description provided for @runDone.
  ///
  /// In en, this message translates to:
  /// **'Completed {count} lookups'**
  String runDone(int count);

  /// No description provided for @runFailed.
  ///
  /// In en, this message translates to:
  /// **'Did not finish'**
  String get runFailed;

  /// No description provided for @runStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get runStopped;

  /// No description provided for @runSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String runSeconds(int seconds);

  /// No description provided for @showActivity.
  ///
  /// In en, this message translates to:
  /// **'Show steps'**
  String get showActivity;

  /// No description provided for @hideActivity.
  ///
  /// In en, this message translates to:
  /// **'Hide steps'**
  String get hideActivity;

  /// No description provided for @replyPlan.
  ///
  /// In en, this message translates to:
  /// **'The plan is ready. Review it before executing.'**
  String get replyPlan;

  /// No description provided for @replyPlanRevised.
  ///
  /// In en, this message translates to:
  /// **'Updated the plan with your new requirements.'**
  String get replyPlanRevised;

  /// No description provided for @planVersion.
  ///
  /// In en, this message translates to:
  /// **'Plan · version {version}'**
  String planVersion(int version);

  /// No description provided for @planMovies.
  ///
  /// In en, this message translates to:
  /// **'{count} movies'**
  String planMovies(int count);

  /// No description provided for @planSeries.
  ///
  /// In en, this message translates to:
  /// **'{count} series'**
  String planSeries(int count);

  /// No description provided for @planChanges.
  ///
  /// In en, this message translates to:
  /// **'{count} files will change'**
  String planChanges(int count);

  /// No description provided for @planUnchanged.
  ///
  /// In en, this message translates to:
  /// **'{count} unchanged'**
  String planUnchanged(int count);

  /// No description provided for @planSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Replaced'**
  String get planSuperseded;

  /// No description provided for @planRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} items not executed'**
  String planRemaining(int count);

  /// No description provided for @viewChanges.
  ///
  /// In en, this message translates to:
  /// **'Review changes'**
  String get viewChanges;

  /// No description provided for @planPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get planPanelTitle;

  /// No description provided for @noPlanYet.
  ///
  /// In en, this message translates to:
  /// **'No plan yet'**
  String get noPlanYet;

  /// No description provided for @movieLabel.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get movieLabel;

  /// No description provided for @seriesLabel.
  ///
  /// In en, this message translates to:
  /// **'Series'**
  String get seriesLabel;

  /// No description provided for @otherFiles.
  ///
  /// In en, this message translates to:
  /// **'Other files'**
  String get otherFiles;

  /// No description provided for @seasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Season {season}'**
  String seasonLabel(int season);

  /// No description provided for @assistantPromptFolders.
  ///
  /// In en, this message translates to:
  /// **'Create a folder per title and group seasons'**
  String get assistantPromptFolders;

  /// No description provided for @folderLayout.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get folderLayout;

  /// No description provided for @folderMovies.
  ///
  /// In en, this message translates to:
  /// **'Folder per movie'**
  String get folderMovies;

  /// No description provided for @folderSeries.
  ///
  /// In en, this message translates to:
  /// **'Folder per series'**
  String get folderSeries;

  /// No description provided for @folderSeasons.
  ///
  /// In en, this message translates to:
  /// **'Folder per season'**
  String get folderSeasons;

  /// No description provided for @planFolders.
  ///
  /// In en, this message translates to:
  /// **'{count} new folders'**
  String planFolders(int count);

  /// No description provided for @replyLayout.
  ///
  /// In en, this message translates to:
  /// **'Updated the folder structure.'**
  String get replyLayout;

  /// No description provided for @newFolderBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newFolderBadge;

  /// No description provided for @executeOrganizeDetail.
  ///
  /// In en, this message translates to:
  /// **'New folders will be created and files moved or renamed as planned; original folders remain. Execution stops on failure and never overwrites existing files.'**
  String get executeOrganizeDetail;

  /// No description provided for @scrapeMenu.
  ///
  /// In en, this message translates to:
  /// **'Scrape'**
  String get scrapeMenu;

  /// No description provided for @scrapeMetadata.
  ///
  /// In en, this message translates to:
  /// **'Scrape metadata'**
  String get scrapeMetadata;

  /// No description provided for @cleanScrapedFiles.
  ///
  /// In en, this message translates to:
  /// **'Clean scraped files'**
  String get cleanScrapedFiles;

  /// No description provided for @scrapeScanning.
  ///
  /// In en, this message translates to:
  /// **'Identifying videos and matching TMDB…'**
  String get scrapeScanning;

  /// No description provided for @scrapeWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing metadata…'**
  String get scrapeWriting;

  /// No description provided for @scrapeNoVideos.
  ///
  /// In en, this message translates to:
  /// **'No videos to scrape'**
  String get scrapeNoVideos;

  /// No description provided for @scrapeMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched {count} videos'**
  String scrapeMatched(int count);

  /// No description provided for @scrapeUnmatched.
  ///
  /// In en, this message translates to:
  /// **'{count} videos could not be identified and will be skipped'**
  String scrapeUnmatched(int count);

  /// No description provided for @scrapeIncludeArtwork.
  ///
  /// In en, this message translates to:
  /// **'Download posters, backdrops and episode stills'**
  String get scrapeIncludeArtwork;

  /// No description provided for @scrapeDetail.
  ///
  /// In en, this message translates to:
  /// **'Videos are identified by file and folder names and matched on TMDB; only names are sent to TMDB. NFO files are written next to videos, and series folders that contain a single series also get tvshow.nfo. Existing files are skipped and never overwritten: clean scraped files first to scrape again. Check the matches before writing.'**
  String get scrapeDetail;

  /// No description provided for @scrapeSelected.
  ///
  /// In en, this message translates to:
  /// **'Scrape {count} selected'**
  String scrapeSelected(int count);

  /// No description provided for @scrapeKindMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get scrapeKindMovie;

  /// No description provided for @scrapeKindEpisode.
  ///
  /// In en, this message translates to:
  /// **'Episode'**
  String get scrapeKindEpisode;

  /// No description provided for @scrapeArtifactsFound.
  ///
  /// In en, this message translates to:
  /// **'Found {count} scraped files'**
  String scrapeArtifactsFound(int count);

  /// No description provided for @noScrapeArtifacts.
  ///
  /// In en, this message translates to:
  /// **'No scraped files found'**
  String get noScrapeArtifacts;

  /// No description provided for @scrapeArtifactNfo.
  ///
  /// In en, this message translates to:
  /// **'NFO'**
  String get scrapeArtifactNfo;

  /// No description provided for @scrapeArtifactImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get scrapeArtifactImage;

  /// No description provided for @cleanSelectedScrapeFiles.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} selected files'**
  String cleanSelectedScrapeFiles(int count);

  /// No description provided for @confirmDeleteScrapeFiles.
  ///
  /// In en, this message translates to:
  /// **'Confirm deletion'**
  String get confirmDeleteScrapeFiles;

  /// No description provided for @scrapeCleanupWarning.
  ///
  /// In en, this message translates to:
  /// **'Selected files will be deleted permanently. Each file is checked again before deletion; changed or missing files are skipped. Matching is based on naming conventions and may include NFO files that were not created by a scraper, such as release notes. Use \"Clean empty folders\" afterwards to remove folders left empty.'**
  String get scrapeCleanupWarning;

  /// No description provided for @scrapeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Scraping cancelled'**
  String get scrapeCancelled;

  /// No description provided for @scrapeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Scraping complete: wrote {written} files, skipped {skipped} existing files'**
  String scrapeCompleted(String written, String skipped);

  /// No description provided for @scrapeStopped.
  ///
  /// In en, this message translates to:
  /// **'Scraping stopped: wrote {written} files, skipped {skipped} existing files; {error}'**
  String scrapeStopped(String written, String skipped, String error);

  /// No description provided for @scrapeCleanupCompleted.
  ///
  /// In en, this message translates to:
  /// **'Cleanup complete: deleted {deleted} scraped files, skipped {skipped} files'**
  String scrapeCleanupCompleted(String deleted, String skipped);

  /// No description provided for @scrapeCleanupStopped.
  ///
  /// In en, this message translates to:
  /// **'Cleanup stopped: deleted {deleted} scraped files, skipped {skipped} files; {error}'**
  String scrapeCleanupStopped(String deleted, String skipped, String error);

  /// No description provided for @scrapeOutsideScope.
  ///
  /// In en, this message translates to:
  /// **'File is outside the scrape scope'**
  String get scrapeOutsideScope;

  /// No description provided for @scrapeCleanupOutsideScope.
  ///
  /// In en, this message translates to:
  /// **'File is outside the cleanup scope'**
  String get scrapeCleanupOutsideScope;

  /// No description provided for @invalidTmdbDetails.
  ///
  /// In en, this message translates to:
  /// **'Invalid TMDB details'**
  String get invalidTmdbDetails;

  /// No description provided for @invalidTmdbImage.
  ///
  /// In en, this message translates to:
  /// **'Invalid TMDB image path'**
  String get invalidTmdbImage;

  /// No description provided for @tmdbImageFailed.
  ///
  /// In en, this message translates to:
  /// **'TMDB image download failed'**
  String get tmdbImageFailed;

  /// No description provided for @mcpServer.
  ///
  /// In en, this message translates to:
  /// **'MCP Server'**
  String get mcpServer;

  /// No description provided for @mcpDesktopOnly.
  ///
  /// In en, this message translates to:
  /// **'The resident local MCP server is only available on desktop (Linux / macOS / Windows).'**
  String get mcpDesktopOnly;

  /// No description provided for @mcpEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enable local MCP server (auto-start on desktop launch)'**
  String get mcpEnabled;

  /// No description provided for @mcpAllowWrites.
  ///
  /// In en, this message translates to:
  /// **'Allow write operations (execute move / rename)'**
  String get mcpAllowWrites;

  /// No description provided for @mcpAllowWritesHint.
  ///
  /// In en, this message translates to:
  /// **'Read-only by default (browse, scan, TMDB lookup, and plan preview). Enable this to let external agents modify NAS files via execute_rename_plan.'**
  String get mcpAllowWritesHint;

  /// No description provided for @mcpPort.
  ///
  /// In en, this message translates to:
  /// **'Listening port (bound to 127.0.0.1 only)'**
  String get mcpPort;

  /// No description provided for @mcpPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Port must be an integer between 1024 and 65535'**
  String get mcpPortInvalid;

  /// No description provided for @mcpAuthToken.
  ///
  /// In en, this message translates to:
  /// **'Bearer token (optional; leave empty for local access without auth)'**
  String get mcpAuthToken;

  /// No description provided for @mcpGenerateToken.
  ///
  /// In en, this message translates to:
  /// **'Generate token'**
  String get mcpGenerateToken;

  /// No description provided for @mcpStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running · 127.0.0.1:{port}'**
  String mcpStatusRunning(int port);

  /// No description provided for @mcpStatusStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get mcpStatusStarting;

  /// No description provided for @mcpStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get mcpStatusStopped;

  /// No description provided for @mcpStatusError.
  ///
  /// In en, this message translates to:
  /// **'Failed to start: {error}'**
  String mcpStatusError(String error);

  /// No description provided for @mcpEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Endpoints'**
  String get mcpEndpoints;

  /// No description provided for @mcpStreamableEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Streamable HTTP'**
  String get mcpStreamableEndpoint;

  /// No description provided for @mcpSseEndpoint.
  ///
  /// In en, this message translates to:
  /// **'HTTP + SSE (legacy)'**
  String get mcpSseEndpoint;

  /// No description provided for @mcpCopyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get mcpCopyUrl;

  /// No description provided for @mcpCopyClientConfig.
  ///
  /// In en, this message translates to:
  /// **'Copy client config JSON'**
  String get mcpCopyClientConfig;

  /// No description provided for @mcpCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get mcpCopied;

  /// No description provided for @mcpRestart.
  ///
  /// In en, this message translates to:
  /// **'Restart server'**
  String get mcpRestart;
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
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
