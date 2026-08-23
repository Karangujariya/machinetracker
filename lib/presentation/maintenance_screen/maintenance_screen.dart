import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../services/language_service.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final LanguageService _lang = LanguageService();
  final List<_MaintenancePart> _parts = [
    _MaintenancePart(
      name: 'Engine Oil',
      nameGu: 'એન્જિન ઓઇલ',
      icon: Icons.opacity_rounded,
      hoursRemaining: 72,
      totalInterval: 250,
      lastServiceDate: '10/07/2025',
      lastServiceHours: 6048,
      currentHours: 6120,
      notes: 'Use 15W-40 grade oil',
    ),
    _MaintenancePart(
      name: 'Hydraulic Oil',
      nameGu: 'હાઇડ્રોલિક ઓઇલ',
      icon: Icons.water_rounded,
      hoursRemaining: 340,
      totalInterval: 500,
      lastServiceDate: '15/05/2025',
      lastServiceHours: 5780,
      currentHours: 6120,
      notes: 'Check for contamination',
    ),
    _MaintenancePart(
      name: 'Greasing',
      nameGu: 'ગ્રીસિંગ',
      icon: Icons.settings_rounded,
      hoursRemaining: 18,
      totalInterval: 50,
      lastServiceDate: '18/08/2025',
      lastServiceHours: 6102,
      currentHours: 6120,
      notes: 'All pivot points and pins',
    ),
    _MaintenancePart(
      name: 'Air Filter',
      nameGu: 'એર ફિલ્ટર',
      icon: Icons.air_rounded,
      hoursRemaining: -15,
      totalInterval: 200,
      lastServiceDate: '01/06/2025',
      lastServiceHours: 5905,
      currentHours: 6120,
      notes: 'Replace if clogged',
    ),
    _MaintenancePart(
      name: 'Tyres',
      nameGu: 'ટાયર',
      icon: Icons.tire_repair_rounded,
      hoursRemaining: 42,
      totalInterval: 100,
      lastServiceDate: '20/07/2025',
      lastServiceHours: 6078,
      currentHours: 6120,
      notes: 'Check pressure and wear',
      isPercentage: true,
      percentageValue: 42,
    ),
    _MaintenancePart(
      name: 'Battery',
      nameGu: 'બેટરી',
      icon: Icons.battery_charging_full_rounded,
      hoursRemaining: 500,
      totalInterval: 500,
      lastServiceDate: '01/01/2025',
      lastServiceHours: 5620,
      currentHours: 6120,
      notes: 'Check terminals and water level',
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
    final overdueItems = _parts.where((p) => p.hoursRemaining < 0).toList();
    final urgentItems = _parts
        .where((p) => p.hoursRemaining >= 0 && p.hoursRemaining <= 25)
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isGu ? 'જાળવણી સિસ્ટમ' : 'Maintenance System',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => _showAddPartDialog(theme),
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
                      _isGu ? 'ઉમેરો' : 'Add Part',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overdueItems.isNotEmpty || urgentItems.isNotEmpty)
              _buildAlertBanner(theme, overdueItems, urgentItems),
            if (overdueItems.isNotEmpty || urgentItems.isNotEmpty)
              const SizedBox(height: 20),
            Text(
              _isGu ? 'ભાગ આરોગ્ય સમયરેખા' : 'Parts Health Timeline',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ..._parts.asMap().entries.map(
              (e) => _buildPartCard(theme, e.value, e.key),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertBanner(
    ThemeData theme,
    List<_MaintenancePart> overdue,
    List<_MaintenancePart> urgent,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.error.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.error.withAlpha(77), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_rounded, color: AppTheme.error, size: 20),
              const SizedBox(width: 8),
              Text(
                '🔴 ${_isGu ? 'કાર્યવાહી જરૂરી' : 'ACTION REQUIRED'}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.error,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...overdue.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_isGu ? p.nameGu : p.name} ${_isGu ? 'ઓવરડ્યૂ' : 'is OVERDUE by'} ${p.hoursRemaining.abs()} ${_isGu ? 'કલાક' : 'hours'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          ...urgent.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppTheme.warning,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${_isGu ? p.nameGu : p.name} ${_isGu ? 'માં' : 'due in'} ${p.hoursRemaining} ${_isGu ? 'કલાક' : 'hours'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartCard(ThemeData theme, _MaintenancePart part, int index) {
    final status = _getPartStatus(part);
    final statusColor = _getStatusColor(status);
    final progressValue = part.isPercentage
        ? (part.percentageValue ?? 0) / 100
        : part.hoursRemaining < 0
        ? 0.0
        : (part.hoursRemaining / part.totalInterval).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withAlpha(64), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(31),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(part.icon, size: 22, color: statusColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isGu ? part.nameGu : part.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      part.isPercentage
                          ? '${part.percentageValue}% ${_isGu ? 'બાકી' : 'remaining'}'
                          : part.hoursRemaining < 0
                          ? '${_isGu ? 'ઓવરડ્યૂ' : 'OVERDUE by'} ${part.hoursRemaining.abs()} h'
                          : '${part.hoursRemaining} h ${_isGu ? 'બાકી' : 'remaining'}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Status badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(31),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Edit button
              GestureDetector(
                onTap: () => _showEditPartDialog(theme, part, index),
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
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: statusColor.withAlpha(31),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_isGu ? 'છેલ્લું' : 'Last'}: ${part.lastServiceDate}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                children: [
                  Text(
                    '${_isGu ? 'અંતરાલ' : 'Interval'}: ${part.totalInterval}h',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Delete button
                  GestureDetector(
                    onTap: () => _confirmDeletePart(index),
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 16,
                      color: AppTheme.error.withAlpha(180),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (part.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 13,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    part.notes,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _getPartStatus(_MaintenancePart part) {
    if (part.isPercentage) {
      final pct = part.percentageValue ?? 0;
      if (pct >= 60) return 'GOOD';
      if (pct >= 30) return 'MODERATE';
      return 'REPLACE';
    }
    if (part.hoursRemaining < 0) return 'OVERDUE';
    if (part.hoursRemaining <= 25) return 'URGENT';
    if (part.hoursRemaining <= 75) return 'SOON';
    return 'GOOD';
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'OVERDUE':
      case 'REPLACE':
        return AppTheme.error;
      case 'URGENT':
      case 'SOON':
      case 'MODERATE':
        return AppTheme.warning;
      default:
        return AppTheme.success;
    }
  }

  void _confirmDeletePart(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          _isGu ? 'ભાગ કાઢી નાખો?' : 'Delete Part?',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        content: Text(
          _isGu
              ? 'શું તમે ખરેખર આ ભાગ કાઢી નાખવા માંગો છો?'
              : 'Are you sure you want to delete this part?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _parts.removeAt(index));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: Text(_isGu ? 'કાઢી નાખો' : 'Delete'),
          ),
        ],
      ),
    );
  }

  void _showEditPartDialog(ThemeData theme, _MaintenancePart part, int index) {
    final nameCtrl = TextEditingController(text: part.name);
    final nameGuCtrl = TextEditingController(text: part.nameGu);
    final intervalCtrl = TextEditingController(
      text: part.totalInterval.toString(),
    );
    final hoursRemainingCtrl = TextEditingController(
      text: part.hoursRemaining.toString(),
    );
    final lastServiceDateCtrl = TextEditingController(
      text: part.lastServiceDate,
    );
    final lastServiceHoursCtrl = TextEditingController(
      text: part.lastServiceHours.toString(),
    );
    final currentHoursCtrl = TextEditingController(
      text: part.currentHours.toString(),
    );
    final notesCtrl = TextEditingController(text: part.notes);
    bool isPercentage = part.isPercentage;
    final percentCtrl = TextEditingController(
      text: (part.percentageValue ?? 0).toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            _isGu ? 'ભાગ સંપાદિત કરો' : 'Edit Part',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(
                  nameCtrl,
                  _isGu ? 'ભાગ નામ (English)' : 'Part Name (English)',
                ),
                const SizedBox(height: 10),
                _dialogField(nameGuCtrl, 'ભાગ નામ (ગુજરાતી)'),
                const SizedBox(height: 10),
                _dialogField(
                  intervalCtrl,
                  _isGu ? 'સર્વિસ અંતરાલ (કલાક)' : 'Service Interval (hours)',
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: isPercentage,
                      onChanged: (v) =>
                          setDialogState(() => isPercentage = v ?? false),
                      activeColor: AppTheme.primary,
                    ),
                    Text(
                      _isGu ? 'ટકાવારી મૂલ્ય' : 'Percentage value',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
                if (isPercentage)
                  _dialogField(
                    percentCtrl,
                    _isGu ? 'ટકાવારી (0-100)' : 'Percentage (0-100)',
                    isNumber: true,
                  )
                else
                  _dialogField(
                    hoursRemainingCtrl,
                    _isGu ? 'બાકી કલાક' : 'Hours Remaining',
                    isNumber: true,
                  ),
                const SizedBox(height: 10),
                _dialogField(
                  lastServiceDateCtrl,
                  _isGu ? 'છેલ્લી સર્વિસ તારીખ' : 'Last Service Date',
                ),
                const SizedBox(height: 10),
                _dialogField(
                  lastServiceHoursCtrl,
                  _isGu ? 'છેલ્લી સર્વિસ કલાક' : 'Last Service Hours',
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                _dialogField(
                  currentHoursCtrl,
                  _isGu ? 'વર્તમાન કલાક' : 'Current Hours',
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                _dialogField(notesCtrl, _isGu ? 'નોંધ' : 'Notes'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  setState(() {
                    _parts[index] = _MaintenancePart(
                      name: nameCtrl.text,
                      nameGu: nameGuCtrl.text.isEmpty
                          ? nameCtrl.text
                          : nameGuCtrl.text,
                      icon: part.icon,
                      hoursRemaining:
                          int.tryParse(hoursRemainingCtrl.text) ??
                          part.hoursRemaining,
                      totalInterval:
                          int.tryParse(intervalCtrl.text) ?? part.totalInterval,
                      lastServiceDate: lastServiceDateCtrl.text,
                      lastServiceHours:
                          int.tryParse(lastServiceHoursCtrl.text) ??
                          part.lastServiceHours,
                      currentHours:
                          int.tryParse(currentHoursCtrl.text) ??
                          part.currentHours,
                      notes: notesCtrl.text,
                      isPercentage: isPercentage,
                      percentageValue: isPercentage
                          ? (int.tryParse(percentCtrl.text) ?? 0)
                          : null,
                    );
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _isGu ? 'ભાગ અપડેટ થયો' : 'Part updated successfully',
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
        ),
      ),
    );
  }

  void _showAddPartDialog(ThemeData theme) {
    final nameCtrl = TextEditingController();
    final nameGuCtrl = TextEditingController();
    final intervalCtrl = TextEditingController();
    final hoursRemainingCtrl = TextEditingController();
    final lastServiceDateCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    bool isPercentage = false;
    final percentCtrl = TextEditingController(text: '100');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            _isGu ? 'ભાગ ઉમેરો' : 'Add Part',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dialogField(
                  nameCtrl,
                  _isGu ? 'ભાગ નામ (English)' : 'Part Name (English)',
                ),
                const SizedBox(height: 10),
                _dialogField(nameGuCtrl, 'ભાગ નામ (ગુજરાતી)'),
                const SizedBox(height: 10),
                _dialogField(
                  intervalCtrl,
                  _isGu ? 'સર્વિસ અંતરાલ (કલાક)' : 'Service Interval (hours)',
                  isNumber: true,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: isPercentage,
                      onChanged: (v) =>
                          setDialogState(() => isPercentage = v ?? false),
                      activeColor: AppTheme.primary,
                    ),
                    Text(
                      _isGu ? 'ટકાવારી મૂલ્ય' : 'Percentage value',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ],
                ),
                if (isPercentage)
                  _dialogField(
                    percentCtrl,
                    _isGu ? 'ટકાવારી (0-100)' : 'Percentage (0-100)',
                    isNumber: true,
                  )
                else
                  _dialogField(
                    hoursRemainingCtrl,
                    _isGu ? 'બાકી કલાક' : 'Hours Remaining',
                    isNumber: true,
                  ),
                const SizedBox(height: 10),
                _dialogField(
                  lastServiceDateCtrl,
                  _isGu ? 'છેલ્લી સર્વિસ તારીખ' : 'Last Service Date',
                ),
                const SizedBox(height: 10),
                _dialogField(notesCtrl, _isGu ? 'નોંધ' : 'Notes'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_isGu ? 'રદ કરો' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.isNotEmpty) {
                  final interval = int.tryParse(intervalCtrl.text) ?? 250;
                  final remaining =
                      int.tryParse(hoursRemainingCtrl.text) ?? interval;
                  setState(() {
                    _parts.add(
                      _MaintenancePart(
                        name: nameCtrl.text,
                        nameGu: nameGuCtrl.text.isEmpty
                            ? nameCtrl.text
                            : nameGuCtrl.text,
                        icon: Icons.build_rounded,
                        hoursRemaining: remaining,
                        totalInterval: interval,
                        lastServiceDate: lastServiceDateCtrl.text.isEmpty
                            ? 'Not serviced'
                            : lastServiceDateCtrl.text,
                        lastServiceHours: 0,
                        currentHours: 0,
                        notes: notesCtrl.text,
                        isPercentage: isPercentage,
                        percentageValue: isPercentage
                            ? (int.tryParse(percentCtrl.text) ?? 100)
                            : null,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                }
              },
              child: Text(_isGu ? 'ઉમેરો' : 'Add'),
            ),
          ],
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
}

class _MaintenancePart {
  final String name;
  final String nameGu;
  final IconData icon;
  final int hoursRemaining;
  final int totalInterval;
  final String lastServiceDate;
  final int lastServiceHours;
  final int currentHours;
  final String notes;
  final bool isPercentage;
  final int? percentageValue;

  const _MaintenancePart({
    required this.name,
    required this.nameGu,
    required this.icon,
    required this.hoursRemaining,
    required this.totalInterval,
    required this.lastServiceDate,
    required this.lastServiceHours,
    required this.currentHours,
    required this.notes,
    this.isPercentage = false,
    this.percentageValue,
  });
}
