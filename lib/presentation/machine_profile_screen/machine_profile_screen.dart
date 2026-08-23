import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/language_service.dart';

class MachineProfileScreen extends StatefulWidget {
  const MachineProfileScreen({super.key});

  @override
  State<MachineProfileScreen> createState() => _MachineProfileScreenState();
}

class _MachineProfileScreenState extends State<MachineProfileScreen>
    with SingleTickerProviderStateMixin {
  final LanguageService _lang = LanguageService();
  late TabController _tabController;
  bool _hasChanges = false;

  // Machine specs
  final _machineNameCtrl = TextEditingController(text: 'AJAX ARGO 4000');
  final _modelYearCtrl = TextEditingController(text: '2019');
  final _machineIdCtrl = TextEditingController(text: 'ARGO-4000-MH12');
  final _chassisCtrl = TextEditingController(text: 'CH-2019-ARGO-00421');
  final _engineCtrl = TextEditingController(text: 'ENG-ARGO-4K-0098');
  final _purchasePriceCtrl = TextEditingController(text: '21,00,000');
  final _purchaseDateCtrl = TextEditingController(text: '15/03/2019');
  final _currentHoursCtrl = TextEditingController(text: '6,120');
  final _loanOutstandingCtrl = TextEditingController(text: '8,75,000');
  final _emiCtrl = TextEditingController(text: '43,750');
  final _rentalRateCtrl = TextEditingController(text: '1,80,000/month');

  // Customer
  final _customerNameCtrl = TextEditingController(
    text: 'Sunrise Constructions',
  );
  final _customerContactCtrl = TextEditingController(text: '+91 98765 43210');
  final _customerSiteCtrl = TextEditingController(text: 'Pune-Nashik Highway');

  // Driver
  final _driverNameCtrl = TextEditingController(text: 'Ramesh Patil');
  final _driverMobileCtrl = TextEditingController(text: '+91 99887 76655');
  final _driverLicenseCtrl = TextEditingController(text: 'MH12-2015-0098765');

  // Insurance
  final _insurerCtrl = TextEditingController(text: 'New India Assurance');
  final _policyCtrl = TextEditingController(text: 'NIA-2024-ARGO-00123');
  final _insuranceExpiryCtrl = TextEditingController(text: '14/03/2026');

  // Document upload state
  final Map<String, String?> _uploadedDocs = {
    'Customer Contract': null,
    'Driver License': null,
    'Insurance Policy': null,
    'RC Book': null,
    'Purchase Invoice': null,
  };

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));

    // Listen to all controllers for changes
    final allControllers = [
      _machineNameCtrl,
      _modelYearCtrl,
      _machineIdCtrl,
      _chassisCtrl,
      _engineCtrl,
      _purchasePriceCtrl,
      _purchaseDateCtrl,
      _currentHoursCtrl,
      _loanOutstandingCtrl,
      _emiCtrl,
      _rentalRateCtrl,
      _customerNameCtrl,
      _customerContactCtrl,
      _customerSiteCtrl,
      _driverNameCtrl,
      _driverMobileCtrl,
      _driverLicenseCtrl,
      _insurerCtrl,
      _policyCtrl,
      _insuranceExpiryCtrl,
    ];
    for (final ctrl in allControllers) {
      ctrl.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  void _onLangChange() => setState(() {});

  void _saveChanges() {
    setState(() => _hasChanges = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 10),
            Text(
              'Changes saved successfully',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final showSaveButton = _tabController.index != 2; // hide on Documents tab
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              'Machine Profile',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'AJAX ARGO 4000',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          tabs: const [
            Tab(text: 'Machine'),
            Tab(text: 'People'),
            Tab(text: 'Documents'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMachineTab(theme),
          _buildPeopleTab(theme),
          _buildDocumentsTab(theme),
        ],
      ),
      bottomNavigationBar: showSaveButton
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saveChanges,
                    icon: const Icon(Icons.save_rounded, size: 20),
                    label: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _hasChanges
                          ? AppTheme.primary
                          : AppTheme.primary.withAlpha(153),
                      foregroundColor: Colors.white,
                      elevation: _hasChanges ? 3 : 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildMachineTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMachineHeader(theme),
          const SizedBox(height: 20),
          _buildSection(theme, 'Machine Specifications', [
            _buildField(
              'Machine Name',
              _machineNameCtrl,
              icon: Icons.precision_manufacturing_rounded,
            ),
            _buildField(
              'Model Year',
              _modelYearCtrl,
              icon: Icons.calendar_today_rounded,
            ),
            _buildField(
              'Machine ID',
              _machineIdCtrl,
              icon: Icons.qr_code_rounded,
            ),
            _buildField(
              'Chassis Number',
              _chassisCtrl,
              icon: Icons.confirmation_number_rounded,
            ),
            _buildField(
              'Engine Number',
              _engineCtrl,
              icon: Icons.settings_rounded,
            ),
          ]),
          const SizedBox(height: 20),
          _buildSection(theme, 'Purchase & Financial', [
            _buildField(
              'Purchase Price (₹)',
              _purchasePriceCtrl,
              icon: Icons.currency_rupee_rounded,
            ),
            _buildField(
              'Purchase Date',
              _purchaseDateCtrl,
              icon: Icons.event_rounded,
            ),
            _buildField(
              'Current Hours',
              _currentHoursCtrl,
              icon: Icons.timer_rounded,
            ),
            _buildField(
              'Loan Outstanding (₹)',
              _loanOutstandingCtrl,
              icon: Icons.account_balance_rounded,
            ),
            _buildField(
              'Monthly EMI (₹)',
              _emiCtrl,
              icon: Icons.payment_rounded,
            ),
            _buildField(
              'Rental Rate',
              _rentalRateCtrl,
              icon: Icons.monetization_on_rounded,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildMachineHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(51),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.precision_manufacturing_rounded,
              size: 32,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AJAX ARGO 4000',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Model Year: 2019',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withAlpha(204),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatChip('6,120 hrs', Icons.timer_rounded),
                    const SizedBox(width: 8),
                    _buildStatChip('Active', Icons.circle, isGreen: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, IconData icon, {bool isGreen = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(51),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: isGreen ? const Color(0xFF4ADE80) : Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          _buildSection(theme, '👤 Customer Details', [
            _buildField(
              'Company Name',
              _customerNameCtrl,
              icon: Icons.business_rounded,
            ),
            _buildField(
              'Contact Person',
              _customerContactCtrl,
              icon: Icons.phone_rounded,
            ),
            _buildField(
              'Site Location',
              _customerSiteCtrl,
              icon: Icons.location_on_rounded,
            ),
          ]),
          const SizedBox(height: 20),
          _buildSection(theme, '👨‍🔧 Driver Details', [
            _buildField(
              'Driver Name',
              _driverNameCtrl,
              icon: Icons.person_rounded,
            ),
            _buildField(
              'Mobile Number',
              _driverMobileCtrl,
              icon: Icons.phone_android_rounded,
            ),
            _buildField(
              'License Number',
              _driverLicenseCtrl,
              icon: Icons.badge_rounded,
            ),
          ]),
          const SizedBox(height: 20),
          _buildSection(theme, '🛡️ Insurance Details', [
            _buildField(
              'Insurer Name',
              _insurerCtrl,
              icon: Icons.security_rounded,
            ),
            _buildField(
              'Policy Number',
              _policyCtrl,
              icon: Icons.policy_rounded,
            ),
            _buildField(
              'Expiry Date',
              _insuranceExpiryCtrl,
              icon: Icons.event_busy_rounded,
            ),
          ]),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildDocumentsTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primary.withAlpha(51),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppTheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Upload photos, PDFs, or screenshots of documents for record keeping.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          ..._uploadedDocs.entries.map(
            (e) => _buildDocumentUploadCard(theme, e.key, e.value),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentUploadCard(
    ThemeData theme,
    String docName,
    String? uploadedPath,
  ) {
    final isUploaded = uploadedPath != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUploaded
              ? AppTheme.success.withAlpha(102)
              : AppTheme.outlineLight,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isUploaded
                  ? AppTheme.success.withAlpha(26)
                  : AppTheme.backgroundLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isUploaded
                  ? Icons.check_circle_rounded
                  : Icons.upload_file_rounded,
              size: 22,
              color: isUploaded ? AppTheme.success : AppTheme.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  docName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  isUploaded ? 'Uploaded ✓' : 'Not uploaded',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isUploaded
                        ? AppTheme.success
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showUploadOptions(docName),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isUploaded ? 'Replace' : 'Upload',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUploadOptions(String docName) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upload $docName',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            _buildUploadOption(
              ctx,
              Icons.camera_alt_rounded,
              'Take Photo',
              const Color(0xFF2563EB),
              docName,
            ),
            _buildUploadOption(
              ctx,
              Icons.photo_library_rounded,
              'Choose from Gallery',
              const Color(0xFF059669),
              docName,
            ),
            _buildUploadOption(
              ctx,
              Icons.picture_as_pdf_rounded,
              'Upload PDF',
              const Color(0xFFD97706),
              docName,
            ),
            _buildUploadOption(
              ctx,
              Icons.screenshot_rounded,
              'Screenshot',
              const Color(0xFF7C3AED),
              docName,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadOption(
    BuildContext ctx,
    IconData icon,
    String label,
    Color color,
    String docName,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      onTap: () {
        Navigator.pop(ctx);
        setState(() {
          _uploadedDocs[docName] =
              'uploaded_${DateTime.now().millisecondsSinceEpoch}';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$docName uploaded successfully'),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSection(ThemeData theme, String title, List<Widget> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.outlineLight, width: 1),
          ),
          child: Column(
            children: fields
                .asMap()
                .entries
                .map(
                  (e) => Column(
                    children: [
                      e.value,
                      if (e.key < fields.length - 1)
                        Divider(
                          height: 1,
                          color: AppTheme.outlineVariantLight,
                          indent: 56,
                        ),
                    ],
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl, {
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary.withAlpha(179),
                  ),
                ),
                const SizedBox(height: 2),
                TextField(
                  controller: ctrl,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.edit_rounded,
            size: 14,
            color: AppTheme.primary.withAlpha(102),
          ),
        ],
      ),
    );
  }
}
