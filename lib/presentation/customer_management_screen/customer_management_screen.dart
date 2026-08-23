import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/language_service.dart';

class CustomerManagementScreen extends StatefulWidget {
  const CustomerManagementScreen({super.key});

  @override
  State<CustomerManagementScreen> createState() =>
      _CustomerManagementScreenState();
}

class _CustomerManagementScreenState extends State<CustomerManagementScreen> {
  final LanguageService _lang = LanguageService();
  final List<_CustomerData> _customers = [
    _CustomerData(
      company: 'Sunrise Constructions',
      contacts: [
        _Contact(
          name: 'Rajesh Sharma',
          phone: '+91 98765 43210',
          role: 'Site Manager',
        ),
        _Contact(
          name: 'Priya Mehta',
          phone: '+91 87654 32109',
          role: 'Accounts',
        ),
      ],
      site: 'Pune-Nashik Highway, KM 42',
      contractStart: '01/04/2025',
      contractEnd: '31/03/2026',
      monthlyMinimum: 180000,
      guaranteedHours: 260,
      actualHours: 214,
      dieselBy: 'Customer',
      driverBy: 'Owner',
      maintenanceBy: 'Owner',
      paymentTerms: 'Monthly, 7th of next month',
    ),
    _CustomerData(
      company: 'Bharat Infra Ltd',
      contacts: [
        _Contact(
          name: 'Suresh Patil',
          phone: '+91 77665 54433',
          role: 'Project Head',
        ),
      ],
      site: 'Nashik Ring Road',
      contractStart: '15/06/2025',
      contractEnd: '14/06/2026',
      monthlyMinimum: 165000,
      guaranteedHours: 240,
      actualHours: 198,
      dieselBy: 'Owner',
      driverBy: 'Customer',
      maintenanceBy: 'Owner',
      paymentTerms: 'Monthly, 10th of next month',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _lang.addListener(_onLangChange);
  }

  void _onLangChange() => setState(() {});

  @override
  void dispose() {
    _lang.removeListener(_onLangChange);
    super.dispose();
  }

  bool get _isGu => _lang.isGujarati;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _lang.t('Customers', 'ગ્રાહકો'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showAddEditCustomerDialog(theme, null, null),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isGu ? 'ઉમેરો' : 'Add',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: _customers.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.business_outlined,
                    size: 64,
                    color: AppTheme.primary.withAlpha(100),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isGu ? 'કોઈ ગ્રાહક નથી' : 'No customers yet',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              physics: const BouncingScrollPhysics(),
              itemCount: _customers.length,
              itemBuilder: (ctx, i) =>
                  _buildCustomerCard(theme, _customers[i], i),
            ),
    );
  }

  Widget _buildCustomerCard(
    ThemeData theme,
    _CustomerData customer,
    int index,
  ) {
    final utilPercent = customer.guaranteedHours > 0
        ? (customer.actualHours / customer.guaranteedHours).clamp(0.0, 1.0)
        : 0.0;
    final utilColor = utilPercent >= 0.9
        ? AppTheme.success
        : utilPercent >= 0.6
        ? AppTheme.warning
        : AppTheme.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.outlineLight, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.primary.withAlpha(20),
                  AppTheme.primary.withAlpha(5),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withAlpha(38),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.business_rounded,
                    size: 22,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.company,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              customer.site,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Edit button
                GestureDetector(
                  onTap: () =>
                      _showAddEditCustomerDialog(theme, customer, index),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.edit_rounded,
                      size: 16,
                      color: AppTheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Delete button
                GestureDetector(
                  onTap: () => _confirmDelete(index),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppTheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Utilisation bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${customer.actualHours.toStringAsFixed(0)} / ${customer.guaranteedHours.toStringAsFixed(0)} ${_isGu ? 'કલાક' : 'HOURS'}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: utilColor,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: utilColor.withAlpha(31),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${(utilPercent * 100).toStringAsFixed(0)}% ${_isGu ? 'ઉપયોગ' : 'utilised'}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: utilColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: utilPercent,
                    minHeight: 10,
                    backgroundColor: utilColor.withAlpha(31),
                    valueColor: AlwaysStoppedAnimation<Color>(utilColor),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₹${_formatAmount(customer.monthlyMinimum)}/${_isGu ? 'મહિનો' : 'month'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${customer.contractStart} – ${customer.contractEnd}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Contacts
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isGu ? 'સંપર્ક' : 'Contacts',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ...customer.contacts.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.person_rounded,
                          size: 14,
                          color: AppTheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${c.name} (${c.role})',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          c.phone,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'ગ્રાહક કાઢી નાખો?' : 'Delete Customer?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Text(
          _isGu
              ? 'શું તમે ખરેખર આ ગ્રાહક કાઢી નાખવા માંગો છો?'
              : 'Are you sure you want to delete this customer?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _customers.removeAt(index));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(_isGu ? 'કાઢી નાખો' : 'Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddEditCustomerDialog(
    ThemeData theme,
    _CustomerData? existing,
    int? index,
  ) {
    final companyCtrl = TextEditingController(text: existing?.company ?? '');
    final siteCtrl = TextEditingController(text: existing?.site ?? '');
    final contractStartCtrl = TextEditingController(
      text: existing?.contractStart ?? '',
    );
    final contractEndCtrl = TextEditingController(
      text: existing?.contractEnd ?? '',
    );
    final monthlyMinCtrl = TextEditingController(
      text: existing?.monthlyMinimum.toStringAsFixed(0) ?? '',
    );
    final guaranteedHrsCtrl = TextEditingController(
      text: existing?.guaranteedHours.toStringAsFixed(0) ?? '',
    );
    final actualHrsCtrl = TextEditingController(
      text: existing?.actualHours.toStringAsFixed(0) ?? '',
    );
    final dieselCtrl = TextEditingController(
      text: existing?.dieselBy ?? 'Customer',
    );
    final driverCtrl = TextEditingController(
      text: existing?.driverBy ?? 'Owner',
    );
    final maintenanceCtrl = TextEditingController(
      text: existing?.maintenanceBy ?? 'Owner',
    );
    final paymentTermsCtrl = TextEditingController(
      text: existing?.paymentTerms ?? '',
    );

    // Contacts
    final List<Map<String, TextEditingController>> contactControllers =
        existing != null
        ? existing.contacts
              .map(
                (c) => {
                  'name': TextEditingController(text: c.name),
                  'phone': TextEditingController(text: c.phone),
                  'role': TextEditingController(text: c.role),
                },
              )
              .toList()
        : [
            {
              'name': TextEditingController(),
              'phone': TextEditingController(),
              'role': TextEditingController(),
            },
          ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              existing == null
                  ? (_isGu ? 'ગ્રાહક ઉમેરો' : 'Add Customer')
                  : (_isGu ? 'ગ્રાહક સંપાદિત કરો' : 'Edit Customer'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionLabel(_isGu ? 'કંપની માહિતી' : 'Company Info'),
                    _dialogField(
                      companyCtrl,
                      _isGu ? 'કંપની નામ' : 'Company Name',
                    ),
                    const SizedBox(height: 10),
                    _dialogField(siteCtrl, _isGu ? 'સ્થળ' : 'Site Location'),
                    const SizedBox(height: 16),
                    _sectionLabel(_isGu ? 'કરાર' : 'Contract'),
                    _dialogField(
                      contractStartCtrl,
                      _isGu ? 'કરાર શરૂ' : 'Contract Start',
                    ),
                    const SizedBox(height: 10),
                    _dialogField(
                      contractEndCtrl,
                      _isGu ? 'કરાર સમાપ્ત' : 'Contract End',
                    ),
                    const SizedBox(height: 10),
                    _dialogField(
                      monthlyMinCtrl,
                      _isGu ? 'માસિક ન્યૂનતમ (₹)' : 'Monthly Minimum (₹)',
                      isNumber: true,
                    ),
                    const SizedBox(height: 10),
                    _dialogField(
                      guaranteedHrsCtrl,
                      _isGu ? 'ગેરંટી કલાક' : 'Guaranteed Hours',
                      isNumber: true,
                    ),
                    const SizedBox(height: 10),
                    _dialogField(
                      actualHrsCtrl,
                      _isGu ? 'વાસ્તવિક કલાક' : 'Actual Hours',
                      isNumber: true,
                    ),
                    const SizedBox(height: 16),
                    _sectionLabel(_isGu ? 'જવાબદારી' : 'Responsibility'),
                    _dialogField(dieselCtrl, _isGu ? 'ડીઝલ' : 'Diesel By'),
                    const SizedBox(height: 10),
                    _dialogField(driverCtrl, _isGu ? 'ડ્રાઇવર' : 'Driver By'),
                    const SizedBox(height: 10),
                    _dialogField(
                      maintenanceCtrl,
                      _isGu ? 'જાળવણી' : 'Maintenance By',
                    ),
                    const SizedBox(height: 10),
                    _dialogField(
                      paymentTermsCtrl,
                      _isGu ? 'ચૂકવણી શરતો' : 'Payment Terms',
                    ),
                    const SizedBox(height: 16),
                    _sectionLabel(_isGu ? 'સંપર્ક' : 'Contacts'),
                    ...contactControllers.asMap().entries.map(
                      (e) => _buildContactFields(
                        theme,
                        e.value,
                        e.key,
                        contactControllers,
                        setDialogState,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setDialogState(() {
                          contactControllers.add({
                            'name': TextEditingController(),
                            'phone': TextEditingController(),
                            'role': TextEditingController(),
                          });
                        });
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: Text(_isGu ? 'સંપર્ક ઉમેરો' : 'Add Contact'),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (companyCtrl.text.isNotEmpty) {
                    final contacts = contactControllers
                        .where((c) => c['name']!.text.isNotEmpty)
                        .map(
                          (c) => _Contact(
                            name: c['name']!.text,
                            phone: c['phone']!.text,
                            role: c['role']!.text,
                          ),
                        )
                        .toList();
                    if (contacts.isEmpty) {
                      contacts.add(
                        _Contact(
                          name: 'Contact 1',
                          phone: '+91 00000 00000',
                          role: 'Manager',
                        ),
                      );
                    }
                    final newCustomer = _CustomerData(
                      company: companyCtrl.text,
                      contacts: contacts,
                      site: siteCtrl.text,
                      contractStart: contractStartCtrl.text,
                      contractEnd: contractEndCtrl.text,
                      monthlyMinimum: double.tryParse(monthlyMinCtrl.text) ?? 0,
                      guaranteedHours:
                          double.tryParse(guaranteedHrsCtrl.text) ?? 0,
                      actualHours: double.tryParse(actualHrsCtrl.text) ?? 0,
                      dieselBy: dieselCtrl.text,
                      driverBy: driverCtrl.text,
                      maintenanceBy: maintenanceCtrl.text,
                      paymentTerms: paymentTermsCtrl.text,
                    );
                    setState(() {
                      if (index != null) {
                        _customers[index] = newCustomer;
                      } else {
                        _customers.add(newCustomer);
                      }
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          index != null
                              ? (_isGu
                                    ? 'ગ્રાહક અપડેટ થયો'
                                    : 'Customer updated')
                              : (_isGu ? 'ગ્રાહક ઉમેરાયો' : 'Customer added'),
                        ),
                        backgroundColor: AppTheme.success,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                },
                child: Text(_isGu ? 'સાચવો' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContactFields(
    ThemeData theme,
    Map<String, TextEditingController> ctrl,
    int idx,
    List<Map<String, TextEditingController>> list,
    StateSetter setDialogState,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineLight),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${_isGu ? 'સંપર્ક' : 'Contact'} ${idx + 1}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              if (list.length > 1)
                GestureDetector(
                  onTap: () => setDialogState(() => list.removeAt(idx)),
                  child: Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 18,
                    color: AppTheme.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _dialogField(ctrl['name']!, _isGu ? 'નામ' : 'Name'),
          const SizedBox(height: 8),
          _dialogField(ctrl['phone']!, _isGu ? 'ફોન' : 'Phone'),
          const SizedBox(height: 8),
          _dialogField(ctrl['role']!, _isGu ? 'ભૂમિકા' : 'Role'),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppTheme.primary,
        ),
      ),
    );
  }

  Widget _dialogField(
    TextEditingController ctrl,
    String label, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
    );
  }

  String _formatAmount(double amount) {
    if (amount >= 100000) return '${(amount / 100000).toStringAsFixed(1)}L';
    if (amount >= 1000) return '${(amount / 1000).toStringAsFixed(0)}K';
    return amount.toStringAsFixed(0);
  }
}

class _CustomerData {
  final String company;
  final List<_Contact> contacts;
  final String site;
  final String contractStart;
  final String contractEnd;
  final double monthlyMinimum;
  final double guaranteedHours;
  final double actualHours;
  final String dieselBy;
  final String driverBy;
  final String maintenanceBy;
  final String paymentTerms;

  const _CustomerData({
    required this.company,
    required this.contacts,
    required this.site,
    required this.contractStart,
    required this.contractEnd,
    required this.monthlyMinimum,
    required this.guaranteedHours,
    required this.actualHours,
    required this.dieselBy,
    required this.driverBy,
    required this.maintenanceBy,
    required this.paymentTerms,
  });
}

class _Contact {
  final String name;
  final String phone;
  final String role;
  const _Contact({required this.name, required this.phone, required this.role});
}