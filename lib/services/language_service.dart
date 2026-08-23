import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LanguageService extends ChangeNotifier {
  static final LanguageService _instance = LanguageService._internal();
  factory LanguageService() => _instance;
  LanguageService._internal();

  static const String _langKey = 'app_language';
  bool _isGujarati = false;

  bool get isGujarati => _isGujarati;
  String get currentLang => _isGujarati ? 'gu' : 'en';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isGujarati = prefs.getBool(_langKey) ?? false;
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _isGujarati = !_isGujarati;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_langKey, _isGujarati);
    notifyListeners();
  }

  String t(String en, String gu) => _isGujarati ? gu : en;
}

// Global strings class for all app text
class AppStrings {
  static final LanguageService _lang = LanguageService();

  static String get appTitle => _lang.t('MachineTracker', 'મશીન ટ્રેકર');

  // Navigation
  static String get navDashboard => _lang.t('Dashboard', 'ડેશબોર્ડ');
  static String get navExpenses => _lang.t('Expenses', 'ખર્ચ');
  static String get navAdd => _lang.t('Add', 'ઉમેરો');
  static String get navHistory => _lang.t('History', 'ઇતિહાસ');

  // Common
  static String get save => _lang.t('Save', 'સાચવો');
  static String get cancel => _lang.t('Cancel', 'રદ કરો');
  static String get edit => _lang.t('Edit', 'સંપાદિત');
  static String get delete => _lang.t('Delete', 'કાઢી નાખો');
  static String get add => _lang.t('Add', 'ઉમેરો');
  static String get close => _lang.t('Close', 'બંધ');
  static String get confirm => _lang.t('Confirm', 'પુષ્ટિ');
  static String get ok => _lang.t('OK', 'ઠીક');
  static String get yes => _lang.t('Yes', 'હા');
  static String get no => _lang.t('No', 'ના');
  static String get search => _lang.t('Search', 'શોધો');
  static String get filter => _lang.t('Filter', 'ફિલ્ટર');
  static String get all => _lang.t('All', 'બધા');
  static String get total => _lang.t('Total', 'કુલ');
  static String get amount => _lang.t('Amount', 'રકમ');
  static String get date => _lang.t('Date', 'તારીખ');
  static String get note => _lang.t('Note', 'નોંધ');
  static String get submit => _lang.t('Submit', 'સબમિટ');
  static String get loading => _lang.t('Loading...', 'લોડ થઈ રહ્યું છે...');
  static String get noData => _lang.t('No data found', 'કોઈ ડેટા મળ્યો નથી');
  static String get language => _lang.t('Language', 'ભાષા');
  static String get english => _lang.t('English', 'અંગ્રેજી');
  static String get gujarati => _lang.t('Gujarati', 'ગુજરાતી');

  // Machine Dashboard
  static String get machineDashboard =>
      _lang.t('Machine Dashboard', 'મશીન ડેશબોર્ડ');
  static String get machineStatus => _lang.t('Machine Status', 'મશીન સ્થિતિ');
  static String get currentLocation =>
      _lang.t('Current Location', 'વર્તમાન સ્થાન');
  static String get todayHours => _lang.t("Today's Hours", 'આજના કલાક');
  static String get monthlyHours => _lang.t('Monthly Hours', 'માસિક કલાક');
  static String get monthRevenue =>
      _lang.t('This Month Revenue', 'આ મહિનાની આવક');
  static String get driverCost => _lang.t('Driver Cost', 'ડ્રાઇવર ખર્ચ');
  static String get maintenance => _lang.t('Maintenance', 'જાળવણી');
  static String get emi => _lang.t('EMI', 'ઈ.એમ.આઈ.');
  static String get netCash => _lang.t('Net Cash', 'ચોખ્ખી રોકડ');
  static String get machineHealth => _lang.t('Machine Health', 'મશીન આરોગ્ય');
  static String get healthy => _lang.t('HEALTHY', 'સ્વસ્થ');
  static String get working => _lang.t('WORKING', 'કાર્યરત');
  static String get idle => _lang.t('IDLE', 'નિષ્ક્રિય');
  static String get showLocation => _lang.t('Show Location', 'સ્થાન બતાવો');
  static String get editValue => _lang.t('Edit Value', 'મૂલ્ય સંપાદિત');
  static String get quickActions => _lang.t('Quick Actions', 'ઝડપી ક્રિયાઓ');
  static String get viewProfile => _lang.t('Machine Profile', 'મશીન પ્રોફાઇલ');
  static String get dailyReport => _lang.t('Daily Report', 'દૈનિક અહેવાલ');
  static String get customers => _lang.t('Customers', 'ગ્રાહકો');
  static String get moneyDashboard =>
      _lang.t('Money Dashboard', 'નાણા ડેશબોર્ડ');
  static String get maintenanceTitle => _lang.t('Maintenance', 'જાળવણી');

  // Expense Dashboard
  static String get expenseDashboard =>
      _lang.t('Expense Dashboard', 'ખર્ચ ડેશબોર્ડ');
  static String get totalSpent => _lang.t('Total Spent', 'કુલ ખર્ચ');
  static String get partnerBalance =>
      _lang.t('Partner Balance', 'ભાગીદાર બેલેન્સ');
  static String get settle => _lang.t('Settle', 'સેટલ');
  static String get recentExpenses =>
      _lang.t('Recent Expenses', 'તાજેતરના ખર્ચ');
  static String get viewAll => _lang.t('View All', 'બધા જુઓ');
  static String get day => _lang.t('DAY', 'દિવસ');
  static String get week => _lang.t('WEEK', 'અઠવાડિયું');
  static String get month => _lang.t('MONTH', 'મહિનો');
  static String get year => _lang.t('YEAR', 'વર્ષ');
  static String get youOwe => _lang.t('You Owe', 'તમે આપવાના');
  static String get theyOwe => _lang.t('They Owe', 'તેઓ આપવાના');
  static String get balanced => _lang.t('Balanced', 'સંતુલિત');
  static String get addExpense => _lang.t('Add Expense', 'ખર્ચ ઉમેરો');

  // Add/Edit Expense
  static String get addEditExpense => _lang.t('Add Expense', 'ખર્ચ ઉમેરો');
  static String get editExpense => _lang.t('Edit Expense', 'ખર્ચ સંપાદિત');
  static String get category => _lang.t('Category', 'શ્રેણી');
  static String get petrol => _lang.t('Petrol', 'પેટ્રોલ');
  static String get repair => _lang.t('Repair', 'સમારકામ');
  static String get emiCategory => _lang.t('EMI Payment', 'ઈ.એમ.આઈ. ચુકવણી');
  static String get other => _lang.t('Other', 'અન્ય');
  static String get miscellaneous => _lang.t('Miscellaneous', 'વિવિધ');
  static String get description => _lang.t('Description', 'વર્ણન');
  static String get descriptionHint =>
      _lang.t('What was this expense for?', 'આ ખર્ચ શા માટે હતો?');
  static String get amountHint => _lang.t('0.00', '0.00');
  static String get paidBy => _lang.t('Paid By', 'ચૂકવ્યું');
  static String get splitEqually => _lang.t('Split 50/50', '50/50 વહેંચો');
  static String get youPaid => _lang.t('You Paid', 'તમે ચૂકવ્યું');
  static String get partnerPaid => _lang.t('Partner Paid', 'ભાગીદારે ચૂકવ્યું');
  static String get proofAttachments =>
      _lang.t('Proof Attachments', 'પ્રૂફ જોડાણ');
  static String get addProof => _lang.t('Add Proof', 'પ્રૂફ ઉમેરો');
  static String get cameraPhoto => _lang.t('Camera Photo', 'કેમેરા ફોટો');
  static String get galleryPhoto => _lang.t('Gallery Photo', 'ગેલેરી ફોટો');
  static String get screenshot => _lang.t('Screenshot', 'સ્ક્રીનશોટ');
  static String get pdf => _lang.t('PDF', 'પીડીએફ');
  static String get webLink => _lang.t('Web Link', 'વેબ લિંક');
  static String get handwrittenNote =>
      _lang.t('Handwritten Note', 'હસ્તલિખિત નોંધ');
  static String get saveExpense => _lang.t('Save Expense', 'ખર્ચ સાચવો');
  static String get eachPays => _lang.t('Each pays', 'દરેક ચૂકવે');

  // Expense History
  static String get expenseHistory => _lang.t('Expense History', 'ખર્ચ ઇતિહાસ');
  static String get noExpenses =>
      _lang.t('No expenses found', 'કોઈ ખર્ચ મળ્યો નથી');
  static String get split => _lang.t('SPLIT', 'વહેંચ્યું');
  static String get settled => _lang.t('SETTLED', 'સેટલ');
  static String get pending => _lang.t('PENDING', 'બાકી');

  // Settlement
  static String get settlementScreen => _lang.t('Settlements', 'સેટલમેન્ટ');
  static String get settleNow => _lang.t('Settle Now', 'હવે સેટલ કરો');
  static String get markSettled =>
      _lang.t('Mark as Settled', 'સેટલ તરીકે ચિહ્નિત');
  static String get partnerOwes =>
      _lang.t('Partner owes you', 'ભાગીદાર તમને આપવાના');
  static String get youOwePartner =>
      _lang.t('You owe partner', 'તમે ભાગીદારને આપવાના');
  static String get allSettled => _lang.t('All Settled!', 'બધું સેટલ!');

  // Machine Profile
  static String get machineProfile =>
      _lang.t('Machine Profile', 'મશીન પ્રોફાઇલ');
  static String get modelYear => _lang.t('Model Year', 'મોડેલ વર્ષ');
  static String get machineId => _lang.t('Machine ID', 'મશીન આઈડી');
  static String get chassisNumber => _lang.t('Chassis Number', 'ચેસિસ નંબર');
  static String get engineNumber => _lang.t('Engine Number', 'એન્જિન નંબર');
  static String get purchasePrice => _lang.t('Purchase Price', 'ખરીદ કિંમત');
  static String get purchaseDate => _lang.t('Purchase Date', 'ખરીદ તારીખ');
  static String get currentHours => _lang.t('Current Hours', 'વર્તમાન કલાક');
  static String get loanOutstanding => _lang.t('Loan Outstanding', 'લોન બાકી');
  static String get rentalRate => _lang.t('Rental Rate', 'ભાડા દર');
  static String get machineSpecs => _lang.t('Machine Specs', 'મશીન સ્પેક્સ');
  static String get people => _lang.t('People', 'લોકો');
  static String get documents => _lang.t('Documents', 'દસ્તાવેજો');
  static String get uploadDocument =>
      _lang.t('Upload Document', 'દસ્તાવેજ અપલોડ');
  static String get insurance => _lang.t('Insurance', 'વીમો');
  static String get driver => _lang.t('Driver', 'ડ્રાઇવર');
  static String get customer => _lang.t('Customer', 'ગ્રાહક');

  // Daily Report
  static String get dailyReportTitle =>
      _lang.t('Daily Machine Report', 'દૈનિક મશીન અહેવાલ');
  static String get startHours => _lang.t('Start Hours', 'શરૂ કલાક');
  static String get endHours => _lang.t('End Hours', 'અંત કલાક');
  static String get totalWorkingHours =>
      _lang.t('Total Working Hours', 'કુલ કામ કલાક');
  static String get location => _lang.t('Location', 'સ્થાન');
  static String get site => _lang.t('Site/Customer', 'સ્થળ/ગ્રાહક');
  static String get startProof => _lang.t('Start Proof', 'શરૂ પ્રૂફ');
  static String get endProof => _lang.t('End Proof', 'અંત પ્રૂફ');
  static String get submitReport => _lang.t('Submit Report', 'અહેવાલ સબમિટ');
  static String get proofOfWork => _lang.t('Proof of Work', 'કામ પ્રૂફ');

  // Customer Management
  static String get customersTitle => _lang.t('Customers', 'ગ્રાહકો');
  static String get addCustomer => _lang.t('Add Customer', 'ગ્રાહક ઉમેરો');
  static String get company => _lang.t('Company', 'કંપની');
  static String get contactPerson =>
      _lang.t('Contact Person', 'સંપર્ક વ્યક્તિ');
  static String get contractStart => _lang.t('Contract Start', 'કરાર શરૂ');
  static String get contractEnd => _lang.t('Contract End', 'કરાર સમાપ્ત');
  static String get monthlyMinimum =>
      _lang.t('Monthly Minimum', 'માસિક ન્યૂનતમ');
  static String get guaranteedHours =>
      _lang.t('Guaranteed Hours', 'ગેરંટી કલાક');
  static String get dieselResponsibility =>
      _lang.t('Diesel Responsibility', 'ડીઝલ જવાબદારી');
  static String get driverResponsibility =>
      _lang.t('Driver Responsibility', 'ડ્રાઇવર જવાબદારી');
  static String get maintenanceResponsibility =>
      _lang.t('Maintenance Responsibility', 'જાળવણી જવાบदारी');
  static String get paymentTerms => _lang.t('Payment Terms', 'ચુકવણી શરતો');
  static String get utilisation => _lang.t('Utilisation', 'ઉપયોગ');
  static String get hoursUtilised => _lang.t('hours utilised', 'કલાક ઉપયોગ');

  // Money Dashboard
  static String get monthlyPnL => _lang.t('Monthly P&L', 'માસિક નફો-નુકસાન');
  static String get emiSimulator =>
      _lang.t('EMI Simulator', 'ઈ.એમ.આઈ. સિમ્યુલેટર');
  static String get income => _lang.t('Income', 'આવક');
  static String get expenses => _lang.t('Expenses', 'ખર્ચ');
  static String get netProfit => _lang.t('Net Profit', 'ચોખ્ખો નફો');
  static String get rental => _lang.t('Rental', 'ભાડું');
  static String get machinePrice => _lang.t('Machine Price', 'મશીન કિંમત');
  static String get downPayment => _lang.t('Down Payment', 'ડાઉન પેમેન્ટ');
  static String get loanAmount => _lang.t('Loan Amount', 'લોન રકમ');
  static String get interestRate => _lang.t('Interest Rate', 'વ્યાજ દર');
  static String get tenure => _lang.t('Tenure (months)', 'મુદ્દત (મહિના)');
  static String get totalInterest => _lang.t('Total Interest', 'કુલ વ્યાજ');
  static String get totalRepayment => _lang.t('Total Repayment', 'કુલ ચુકવણી');
  static String get monthlySurplus => _lang.t('Monthly Surplus', 'માસિક વધારો');
  static String get breakEvenRental =>
      _lang.t('Break-even Rental', 'બ્રેક-ઇવન ભાડું');
  static String get monthsToRecover =>
      _lang.t('Months to Recover', 'પુનઃ પ્રાપ્ત કરવાના મહિના');

  // Maintenance
  static String get maintenanceSystem =>
      _lang.t('Maintenance System', 'જાળવણી સિસ્ટમ');
  static String get engineOil => _lang.t('Engine Oil', 'એન્જિન ઓઇલ');
  static String get hydraulicOil => _lang.t('Hydraulic Oil', 'હાઇડ્રોલિક ઓઇલ');
  static String get greasing => _lang.t('Greasing', 'ગ્રીસિંગ');
  static String get airFilter => _lang.t('Air Filter', 'એર ફિલ્ટર');
  static String get tyres => _lang.t('Tyres', 'ટાયર');
  static String get battery => _lang.t('Battery', 'બેટરી');
  static String get overdue => _lang.t('OVERDUE', 'બાકી');
  static String get good => _lang.t('GOOD', 'સારું');
  static String get urgent => _lang.t('URGENT', 'તાત્કાલિક');
  static String get hoursRemaining => _lang.t('h remaining', 'કલાક બાકી');
  static String get addPart => _lang.t('Add Part', 'ભાગ ઉમેરો');
  static String get actionRequired =>
      _lang.t('ACTION REQUIRED', 'ક્રિયા જરૂરી');
}
