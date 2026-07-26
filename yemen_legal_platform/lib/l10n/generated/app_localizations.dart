import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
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
    Locale('ar'),
    Locale('en')
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Mizan - Yemen Legal Platform'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Your Integrated Legal Platform'**
  String get appTagline;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get commonSearch;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// No description provided for @commonNoData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get commonNoData;

  /// No description provided for @commonError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get commonError;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get commonSubmit;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @commonActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get commonActive;

  /// No description provided for @commonInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get commonInactive;

  /// No description provided for @commonPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get commonPublished;

  /// No description provided for @commonDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get commonDraft;

  /// No description provided for @commonStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get commonStatus;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get commonDescription;

  /// No description provided for @commonPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get commonPhone;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get commonAddress;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get commonTime;

  /// No description provided for @commonAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get commonAmount;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get commonFilter;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonSort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get commonSort;

  /// No description provided for @authLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLogin;

  /// No description provided for @authRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegister;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get authConfirmPassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authNoAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccount;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccount;

  /// No description provided for @authLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get authLoginButton;

  /// No description provided for @authRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authRegisterButton;

  /// No description provided for @authLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get authLogout;

  /// No description provided for @authName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authName;

  /// No description provided for @authSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Select your role'**
  String get authSelectRole;

  /// No description provided for @authSelectFirm.
  ///
  /// In en, this message translates to:
  /// **'Select Law Firm'**
  String get authSelectFirm;

  /// No description provided for @authFirmRequired.
  ///
  /// In en, this message translates to:
  /// **'You must select a firm to continue'**
  String get authFirmRequired;

  /// No description provided for @authRoleEngineer.
  ///
  /// In en, this message translates to:
  /// **'System Engineer'**
  String get authRoleEngineer;

  /// No description provided for @authRoleLeadLawyer.
  ///
  /// In en, this message translates to:
  /// **'Lead Lawyer'**
  String get authRoleLeadLawyer;

  /// No description provided for @authRoleTrainee.
  ///
  /// In en, this message translates to:
  /// **'Trainee'**
  String get authRoleTrainee;

  /// No description provided for @authRoleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get authRoleClient;

  /// No description provided for @authRolePublic.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get authRolePublic;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get authPasswordRequired;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get authEmailRequired;

  /// No description provided for @authEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authEmailInvalid;

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get authNameRequired;

  /// No description provided for @authPasswordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordMinLength;

  /// No description provided for @authPasswordNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get authPasswordNotMatch;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navLaws.
  ///
  /// In en, this message translates to:
  /// **'Laws'**
  String get navLaws;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navCases.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get navCases;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get navInvoices;

  /// No description provided for @navDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get navDocuments;

  /// No description provided for @navChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navAiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get navAiAssistant;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Legal Library'**
  String get navLibrary;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Legal Library'**
  String get libraryTitle;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No documents in the library'**
  String get libraryEmpty;

  /// No description provided for @librarySearch.
  ///
  /// In en, this message translates to:
  /// **'Search the legal library...'**
  String get librarySearch;

  /// No description provided for @libraryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No search results'**
  String get libraryNoResults;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @navFirms.
  ///
  /// In en, this message translates to:
  /// **'Firms'**
  String get navFirms;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navMonitor.
  ///
  /// In en, this message translates to:
  /// **'Monitor'**
  String get navMonitor;

  /// No description provided for @navAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get navAuditLog;

  /// No description provided for @engineerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Engineer Dashboard'**
  String get engineerDashboard;

  /// No description provided for @engineerStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'System Statistics'**
  String get engineerStatsTitle;

  /// No description provided for @engineerTotalFirms.
  ///
  /// In en, this message translates to:
  /// **'Total Firms'**
  String get engineerTotalFirms;

  /// No description provided for @engineerTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total Users'**
  String get engineerTotalUsers;

  /// No description provided for @engineerActiveCases.
  ///
  /// In en, this message translates to:
  /// **'Active Cases'**
  String get engineerActiveCases;

  /// No description provided for @engineerSystemHealth.
  ///
  /// In en, this message translates to:
  /// **'System Health'**
  String get engineerSystemHealth;

  /// No description provided for @engineerQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get engineerQuickActions;

  /// No description provided for @engineerRecentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent Activity'**
  String get engineerRecentActivity;

  /// No description provided for @engineerFirmManagement.
  ///
  /// In en, this message translates to:
  /// **'Firm Management'**
  String get engineerFirmManagement;

  /// No description provided for @engineerAddFirm.
  ///
  /// In en, this message translates to:
  /// **'Add Firm'**
  String get engineerAddFirm;

  /// No description provided for @engineerMonitorTitle.
  ///
  /// In en, this message translates to:
  /// **'System Monitor'**
  String get engineerMonitorTitle;

  /// No description provided for @engineerAuditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get engineerAuditLogTitle;

  /// No description provided for @leadLawyerDashboard.
  ///
  /// In en, this message translates to:
  /// **'Lead Lawyer Dashboard'**
  String get leadLawyerDashboard;

  /// No description provided for @leadLawyerStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Office Statistics'**
  String get leadLawyerStatsTitle;

  /// No description provided for @leadLawyerTeamMembers.
  ///
  /// In en, this message translates to:
  /// **'Team Members'**
  String get leadLawyerTeamMembers;

  /// No description provided for @leadLawyerCasesActive.
  ///
  /// In en, this message translates to:
  /// **'Active Cases'**
  String get leadLawyerCasesActive;

  /// No description provided for @leadLawyerUpcomingSessions.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Sessions'**
  String get leadLawyerUpcomingSessions;

  /// No description provided for @leadLawyerStaffManagement.
  ///
  /// In en, this message translates to:
  /// **'Staff Management'**
  String get leadLawyerStaffManagement;

  /// No description provided for @leadLawyerInviteStaff.
  ///
  /// In en, this message translates to:
  /// **'Invite Member'**
  String get leadLawyerInviteStaff;

  /// No description provided for @leadLawyerFirmSettings.
  ///
  /// In en, this message translates to:
  /// **'Firm Settings'**
  String get leadLawyerFirmSettings;

  /// No description provided for @traineeDashboard.
  ///
  /// In en, this message translates to:
  /// **'Trainee Dashboard'**
  String get traineeDashboard;

  /// No description provided for @traineeTodayTasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Tasks'**
  String get traineeTodayTasks;

  /// No description provided for @traineeAssignedCases.
  ///
  /// In en, this message translates to:
  /// **'Assigned Cases'**
  String get traineeAssignedCases;

  /// No description provided for @traineeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get traineeNotifications;

  /// No description provided for @clientDashboard.
  ///
  /// In en, this message translates to:
  /// **'Client Dashboard'**
  String get clientDashboard;

  /// No description provided for @clientMyCase.
  ///
  /// In en, this message translates to:
  /// **'My Case'**
  String get clientMyCase;

  /// No description provided for @clientQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Quick Links'**
  String get clientQuickLinks;

  /// No description provided for @clientUpcomingDates.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Dates'**
  String get clientUpcomingDates;

  /// No description provided for @clientPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get clientPayments;

  /// No description provided for @clientAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get clientAppointments;

  /// No description provided for @lawsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Laws'**
  String get lawsListTitle;

  /// No description provided for @lawsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Law Details'**
  String get lawsDetailTitle;

  /// No description provided for @lawsNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get lawsNumber;

  /// No description provided for @lawsYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get lawsYear;

  /// No description provided for @lawsCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get lawsCategory;

  /// No description provided for @lawsChapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters & Articles'**
  String get lawsChapters;

  /// No description provided for @lawsArticles.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get lawsArticles;

  /// No description provided for @lawsArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get lawsArticle;

  /// No description provided for @lawsNoChapters.
  ///
  /// In en, this message translates to:
  /// **'No chapters yet'**
  String get lawsNoChapters;

  /// No description provided for @lawsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search laws and articles...'**
  String get lawsSearchHint;

  /// No description provided for @lawsSearchStart.
  ///
  /// In en, this message translates to:
  /// **'Start searching laws and articles'**
  String get lawsSearchStart;

  /// No description provided for @lawsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get lawsNoResults;

  /// No description provided for @lawsNoLaws.
  ///
  /// In en, this message translates to:
  /// **'No laws yet'**
  String get lawsNoLaws;

  /// No description provided for @lawsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Law not found'**
  String get lawsNotFound;

  /// No description provided for @clientsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsListTitle;

  /// No description provided for @clientsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Client'**
  String get clientsAddTitle;

  /// No description provided for @clientsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Client'**
  String get clientsEditTitle;

  /// No description provided for @clientsDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Client Details'**
  String get clientsDetailTitle;

  /// No description provided for @clientsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search clients...'**
  String get clientsSearchHint;

  /// No description provided for @clientsNoClients.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get clientsNoClients;

  /// No description provided for @clientsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Client not found'**
  String get clientsNotFound;

  /// No description provided for @clientsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get clientsName;

  /// No description provided for @clientsIdNumber.
  ///
  /// In en, this message translates to:
  /// **'ID Number'**
  String get clientsIdNumber;

  /// No description provided for @clientsCasesCount.
  ///
  /// In en, this message translates to:
  /// **'Cases Count'**
  String get clientsCasesCount;

  /// No description provided for @clientsTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get clientsTotalPaid;

  /// No description provided for @clientsTotalDue.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get clientsTotalDue;

  /// No description provided for @clientsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this client?'**
  String get clientsDeleteConfirm;

  /// No description provided for @casesListTitle.
  ///
  /// In en, this message translates to:
  /// **'Cases'**
  String get casesListTitle;

  /// No description provided for @casesAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Case'**
  String get casesAddTitle;

  /// No description provided for @casesEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Case'**
  String get casesEditTitle;

  /// No description provided for @casesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Case Details'**
  String get casesDetailTitle;

  /// No description provided for @casesNumber.
  ///
  /// In en, this message translates to:
  /// **'Case Number'**
  String get casesNumber;

  /// No description provided for @casesClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get casesClient;

  /// No description provided for @casesCourt.
  ///
  /// In en, this message translates to:
  /// **'Court'**
  String get casesCourt;

  /// No description provided for @casesSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get casesSubject;

  /// No description provided for @casesStage.
  ///
  /// In en, this message translates to:
  /// **'Stage'**
  String get casesStage;

  /// No description provided for @casesStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get casesStatus;

  /// No description provided for @casesFilingDate.
  ///
  /// In en, this message translates to:
  /// **'Filing Date'**
  String get casesFilingDate;

  /// No description provided for @casesNextSession.
  ///
  /// In en, this message translates to:
  /// **'Next Session'**
  String get casesNextSession;

  /// No description provided for @casesFeesPaid.
  ///
  /// In en, this message translates to:
  /// **'Fees Paid'**
  String get casesFeesPaid;

  /// No description provided for @casesFeesDue.
  ///
  /// In en, this message translates to:
  /// **'Fees Due'**
  String get casesFeesDue;

  /// No description provided for @casesSessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get casesSessions;

  /// No description provided for @casesTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get casesTimeline;

  /// No description provided for @casesNoSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions'**
  String get casesNoSessions;

  /// No description provided for @casesNoTimeline.
  ///
  /// In en, this message translates to:
  /// **'No events'**
  String get casesNoTimeline;

  /// No description provided for @casesNoCases.
  ///
  /// In en, this message translates to:
  /// **'No cases'**
  String get casesNoCases;

  /// No description provided for @casesNotFound.
  ///
  /// In en, this message translates to:
  /// **'Case not found'**
  String get casesNotFound;

  /// No description provided for @casesStageInvestigation.
  ///
  /// In en, this message translates to:
  /// **'Investigation'**
  String get casesStageInvestigation;

  /// No description provided for @casesStageTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get casesStageTrial;

  /// No description provided for @casesStageAppeal.
  ///
  /// In en, this message translates to:
  /// **'Appeal'**
  String get casesStageAppeal;

  /// No description provided for @casesStageExecution.
  ///
  /// In en, this message translates to:
  /// **'Execution'**
  String get casesStageExecution;

  /// No description provided for @casesStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get casesStatusOpen;

  /// No description provided for @casesStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get casesStatusClosed;

  /// No description provided for @casesStatusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get casesStatusArchived;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get tasksTitle;

  /// No description provided for @tasksTodo.
  ///
  /// In en, this message translates to:
  /// **'To Do'**
  String get tasksTodo;

  /// No description provided for @tasksInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get tasksInProgress;

  /// No description provided for @tasksInReview.
  ///
  /// In en, this message translates to:
  /// **'In Review'**
  String get tasksInReview;

  /// No description provided for @tasksDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tasksDone;

  /// No description provided for @tasksPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get tasksPriorityLow;

  /// No description provided for @tasksPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tasksPriorityMedium;

  /// No description provided for @tasksPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get tasksPriorityHigh;

  /// No description provided for @tasksPriorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get tasksPriorityUrgent;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @invoicesPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicesPaid;

  /// No description provided for @invoicesPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get invoicesPending;

  /// No description provided for @invoicesOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get invoicesOverdue;

  /// No description provided for @invoicesTotalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total Paid'**
  String get invoicesTotalPaid;

  /// No description provided for @invoicesTotalPending.
  ///
  /// In en, this message translates to:
  /// **'Total Pending'**
  String get invoicesTotalPending;

  /// No description provided for @invoicesTotalOverdue.
  ///
  /// In en, this message translates to:
  /// **'Total Overdue'**
  String get invoicesTotalOverdue;

  /// No description provided for @invoicesChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice Distribution'**
  String get invoicesChartTitle;

  /// No description provided for @invoicesNoInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices'**
  String get invoicesNoInvoices;

  /// No description provided for @invoicesRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get invoicesRemaining;

  /// No description provided for @invoicesDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get invoicesDueDate;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsNoDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents'**
  String get documentsNoDocuments;

  /// No description provided for @documentsUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get documentsUpload;

  /// No description provided for @documentsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get documentsDownload;

  /// No description provided for @documentsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon - Document upload'**
  String get documentsComingSoon;

  /// No description provided for @documentsViewComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon - View document'**
  String get documentsViewComingSoon;

  /// No description provided for @documentsDownloadComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon - Document download'**
  String get documentsDownloadComingSoon;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type your message...'**
  String get chatInputHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @aiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiTitle;

  /// No description provided for @aiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Legal AI Assistant'**
  String get aiSubtitle;

  /// No description provided for @aiHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about laws and legal procedures'**
  String get aiHint;

  /// No description provided for @aiInputHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the AI assistant...'**
  String get aiInputHint;

  /// No description provided for @aiClear.
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get aiClear;

  /// No description provided for @aiWelcome.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your question. I am Mizan\'s legal AI assistant. The system is currently under development, and I will soon be able to answer your legal inquiries.'**
  String get aiWelcome;

  /// No description provided for @aiThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get aiThinking;

  /// No description provided for @aiApiKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'OpenAI API key not set. Please enter it from the settings button.'**
  String get aiApiKeyMissing;

  /// No description provided for @aiApiKeyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid API key. Check your key and try again.'**
  String get aiApiKeyInvalid;

  /// No description provided for @aiRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Rate limit exceeded. Try again later.'**
  String get aiRateLimit;

  /// No description provided for @aiTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timeout. Check your internet connection.'**
  String get aiTimeout;

  /// No description provided for @aiNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error occurred.'**
  String get aiNetworkError;

  /// No description provided for @aiApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'OpenAI Settings'**
  String get aiApiKeyTitle;

  /// No description provided for @aiApiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get aiApiKeyLabel;

  /// No description provided for @aiApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your OpenAI API key'**
  String get aiApiKeyHint;

  /// No description provided for @aiModelLabel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get aiModelLabel;

  /// No description provided for @aiApiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get aiApiKeySaved;

  /// No description provided for @aiApiKeyInfo.
  ///
  /// In en, this message translates to:
  /// **'The key is stored locally on your device only.'**
  String get aiApiKeyInfo;

  /// No description provided for @firmInfo.
  ///
  /// In en, this message translates to:
  /// **'Firm Information'**
  String get firmInfo;

  /// No description provided for @firmName.
  ///
  /// In en, this message translates to:
  /// **'Firm Name'**
  String get firmName;

  /// No description provided for @firmPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get firmPlan;

  /// No description provided for @firmMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get firmMembers;

  /// No description provided for @firmSubscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get firmSubscription;

  /// No description provided for @firmActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get firmActive;

  /// No description provided for @firmInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get firmInactive;

  /// No description provided for @monitorServerStatus.
  ///
  /// In en, this message translates to:
  /// **'Server Status'**
  String get monitorServerStatus;

  /// No description provided for @monitorResourceUsage.
  ///
  /// In en, this message translates to:
  /// **'Resource Usage'**
  String get monitorResourceUsage;

  /// No description provided for @monitorCpu.
  ///
  /// In en, this message translates to:
  /// **'CPU'**
  String get monitorCpu;

  /// No description provided for @monitorMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get monitorMemory;

  /// No description provided for @monitorStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get monitorStorage;

  /// No description provided for @monitorActiveConnections.
  ///
  /// In en, this message translates to:
  /// **'Active Connections'**
  String get monitorActiveConnections;

  /// No description provided for @auditLogTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit Log'**
  String get auditLogTitle;

  /// No description provided for @auditLogAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get auditLogAll;

  /// No description provided for @auditLogLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get auditLogLogin;

  /// No description provided for @auditLogCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get auditLogCreate;

  /// No description provided for @auditLogUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get auditLogUpdate;

  /// No description provided for @auditLogDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get auditLogDelete;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get validationEmail;

  /// No description provided for @validationPhone.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get validationPhone;

  /// No description provided for @validationMinLength.
  ///
  /// In en, this message translates to:
  /// **'Must be at least {length} characters'**
  String validationMinLength(Object length);

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created successfully'**
  String get registerSuccess;

  /// No description provided for @authSelectRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a role'**
  String get authSelectRoleRequired;

  /// No description provided for @articleNotFound.
  ///
  /// In en, this message translates to:
  /// **'Article not found'**
  String get articleNotFound;

  /// No description provided for @clientsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'case'**
  String get clientsCountLabel;

  /// No description provided for @casesFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Case Title'**
  String get casesFormTitle;

  /// No description provided for @caseEventHearing.
  ///
  /// In en, this message translates to:
  /// **'Hearing'**
  String get caseEventHearing;

  /// No description provided for @caseEventConsultation.
  ///
  /// In en, this message translates to:
  /// **'Consultation'**
  String get caseEventConsultation;

  /// No description provided for @caseEventRuling.
  ///
  /// In en, this message translates to:
  /// **'Ruling'**
  String get caseEventRuling;

  /// No description provided for @navBookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get navBookmarks;

  /// No description provided for @bookmarksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked articles'**
  String get bookmarksEmpty;

  /// No description provided for @bookmarksAdd.
  ///
  /// In en, this message translates to:
  /// **'Save to bookmarks'**
  String get bookmarksAdd;

  /// No description provided for @bookmarksRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from bookmarks'**
  String get bookmarksRemove;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @calendarNoEvents.
  ///
  /// In en, this message translates to:
  /// **'No events'**
  String get calendarNoEvents;

  /// No description provided for @calendarAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add Event'**
  String get calendarAddEvent;

  /// No description provided for @calendarEventTypeHearing.
  ///
  /// In en, this message translates to:
  /// **'Court Hearing'**
  String get calendarEventTypeHearing;

  /// No description provided for @calendarEventTypeMeeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get calendarEventTypeMeeting;

  /// No description provided for @calendarEventTypeDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get calendarEventTypeDeadline;

  /// No description provided for @calendarEventTypeReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get calendarEventTypeReminder;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @firmCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create New Firm'**
  String get firmCreateNew;

  /// No description provided for @clientDetailDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Client'**
  String get clientDetailDelete;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error occurred, please try again later'**
  String get errorServer;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized access'**
  String get errorUnauthorized;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get errorNotFound;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred'**
  String get errorUnknown;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
