import 'package:flutter/material.dart';

/// Represents a partner in the machine co-ownership
class Partner {
  final String id;
  final String name;
  final Color color;
  final IconData icon;

  const Partner({
    required this.id,
    required this.name,
    required this.color,
    required this.icon,
  });
}

/// Split status for each expense
enum SplitStatus { pending, settled }

/// Represents the split record for an expense
class ExpenseSplit {
  final String expenseId;
  final String payerPartnerId; // who paid the full amount
  final double totalAmount;
  final double halfAmount;
  SplitStatus status;
  String? settlementProof; // optional proof (note/link)
  DateTime? settledAt;

  ExpenseSplit({
    required this.expenseId,
    required this.payerPartnerId,
    required this.totalAmount,
    this.status = SplitStatus.pending,
    this.settlementProof,
    this.settledAt,
  }) : halfAmount = totalAmount / 2;

  bool get isSettled => status == SplitStatus.settled;

  void markSettled({String? proof}) {
    status = SplitStatus.settled;
    settlementProof = proof;
    settledAt = DateTime.now();
  }
}

/// Singleton service managing partnership data
class PartnershipService extends ChangeNotifier {
  static final PartnershipService _instance = PartnershipService._internal();
  factory PartnershipService() => _instance;
  PartnershipService._internal();

  static const Partner partnerA = Partner(
    id: 'partner_a',
    name: 'Partner A (You)',
    color: Color(0xFF1B5E5E),
    icon: Icons.person_rounded,
  );

  static const Partner partnerB = Partner(
    id: 'partner_b',
    name: 'Partner B (Brother)',
    color: Color(0xFF7C3AED),
    icon: Icons.person_outline_rounded,
  );

  static List<Partner> get partners => [partnerA, partnerB];

  // Map of expenseId -> ExpenseSplit
  final Map<String, ExpenseSplit> _splits = {
    'E001': ExpenseSplit(
      expenseId: 'E001',
      payerPartnerId: 'partner_a',
      totalAmount: 2840.0,
      status: SplitStatus.settled,
      settlementProof: 'Paid via UPI on 23 Aug',
      settledAt: DateTime(2026, 8, 23),
    ),
    'E002': ExpenseSplit(
      expenseId: 'E002',
      payerPartnerId: 'partner_a',
      totalAmount: 8400.0,
      status: SplitStatus.pending,
    ),
    'E003': ExpenseSplit(
      expenseId: 'E003',
      payerPartnerId: 'partner_b',
      totalAmount: 22000.0,
      status: SplitStatus.settled,
      settlementProof: 'Bank transfer confirmed',
      settledAt: DateTime(2026, 8, 21),
    ),
    'E004': ExpenseSplit(
      expenseId: 'E004',
      payerPartnerId: 'partner_a',
      totalAmount: 900.0,
      status: SplitStatus.pending,
    ),
    'E005': ExpenseSplit(
      expenseId: 'E005',
      payerPartnerId: 'partner_b',
      totalAmount: 3120.0,
      status: SplitStatus.pending,
    ),
    'E006': ExpenseSplit(
      expenseId: 'E006',
      payerPartnerId: 'partner_a',
      totalAmount: 1200.0,
      status: SplitStatus.settled,
      settlementProof: 'Cash paid',
      settledAt: DateTime(2026, 8, 17),
    ),
    'E007': ExpenseSplit(
      expenseId: 'E007',
      payerPartnerId: 'partner_b',
      totalAmount: 680.0,
      status: SplitStatus.pending,
    ),
    'E008': ExpenseSplit(
      expenseId: 'E008',
      payerPartnerId: 'partner_a',
      totalAmount: 2490.0,
      status: SplitStatus.pending,
    ),
    'E009': ExpenseSplit(
      expenseId: 'E009',
      payerPartnerId: 'partner_b',
      totalAmount: 500.0,
      status: SplitStatus.settled,
      settlementProof: 'Settled in person',
      settledAt: DateTime(2026, 8, 13),
    ),
    'E010': ExpenseSplit(
      expenseId: 'E010',
      payerPartnerId: 'partner_a',
      totalAmount: 4600.0,
      status: SplitStatus.pending,
    ),
  };

  Map<String, ExpenseSplit> get splits => Map.unmodifiable(_splits);

  ExpenseSplit? getSplit(String expenseId) => _splits[expenseId];

  void addSplit(ExpenseSplit split) {
    _splits[split.expenseId] = split;
    notifyListeners();
  }

  void settleSplit(String expenseId, {String? proof}) {
    _splits[expenseId]?.markSettled(proof: proof);
    notifyListeners();
  }

  /// How much Partner B owes Partner A (Partner A paid, pending)
  double get partnerBOwesA {
    double total = 0;
    for (final split in _splits.values) {
      if (split.payerPartnerId == 'partner_a' && !split.isSettled) {
        total += split.halfAmount;
      }
    }
    return total;
  }

  /// How much Partner A owes Partner B (Partner B paid, pending)
  double get partnerAOwesB {
    double total = 0;
    for (final split in _splits.values) {
      if (split.payerPartnerId == 'partner_b' && !split.isSettled) {
        total += split.halfAmount;
      }
    }
    return total;
  }

  /// Net balance: positive = B owes A, negative = A owes B
  double get netBalance => partnerBOwesA - partnerAOwesB;

  /// Total settled amount
  double get totalSettled {
    double total = 0;
    for (final split in _splits.values) {
      if (split.isSettled) total += split.halfAmount;
    }
    return total;
  }

  /// Total pending amount
  double get totalPending {
    double total = 0;
    for (final split in _splits.values) {
      if (!split.isSettled) total += split.halfAmount;
    }
    return total;
  }

  int get pendingCount => _splits.values.where((s) => !s.isSettled).length;

  Partner getPartner(String id) => id == 'partner_a' ? partnerA : partnerB;

  Partner getOtherPartner(String id) => id == 'partner_a' ? partnerB : partnerA;
}
