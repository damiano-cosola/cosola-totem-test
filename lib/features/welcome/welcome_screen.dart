import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/colors.dart';
import '../../data/models/employee.dart';
import '../../data/models/transaction.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/live_clock.dart';
import '../../shared/widgets/initials_avatar.dart';

enum SummaryPeriod { month, year }
enum SummaryFilter { all, free, paid }

class WelcomeScreen extends ConsumerStatefulWidget {
  final String cardUid;
  const WelcomeScreen({super.key, required this.cardUid});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  Employee? _employee;
  bool _notFound = false;
  List<Transaction> _txMonth = [];
  List<Transaction> _txYear = [];
  SummaryPeriod _period = SummaryPeriod.month;
  SummaryFilter _filter = SummaryFilter.all;

  @override
  void initState() {
    super.initState();
    final emp = MockEmployeeDb.findByCardUid(widget.cardUid);
    setState(() {
      _employee = emp;
      _notFound = emp == null;
    });
    if (emp != null) _loadTransactions(emp.id);
  }

  Future<void> _loadTransactions(String empId) async {
    final now = DateTime.now();
    final m = await TransactionStore.forEmployeeInMonth(empId, now);
    final y = await TransactionStore.forEmployeeInYear(empId, now.year);
    if (!mounted) return;
    setState(() {
      _txMonth = m;
      _txYear = y;
    });
  }

  List<Transaction> get _filteredTx {
    final list = _period == SummaryPeriod.month ? _txMonth : _txYear;
    switch (_filter) {
      case SummaryFilter.all:
        return list;
      case SummaryFilter.free:
        return list.where((t) => t.isFree).toList();
      case SummaryFilter.paid:
        return list.where((t) => !t.isFree).toList();
    }
  }

  double get _totalSpent {
    final list = _period == SummaryPeriod.month ? _txMonth : _txYear;
    return list.where((t) => !t.isFree).fold(0.0, (s, t) => s + t.amount);
  }

  int get _totalFree {
    final list = _period == SummaryPeriod.month ? _txMonth : _txYear;
    return list.where((t) => t.isFree).length;
  }

  @override
  Widget build(BuildContext context) {
    if (_notFound) return _buildNotFound();
    if (_employee == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _buildWelcome(_employee!);
  }

  Widget _buildNotFound() {
    return Scaffold(
      backgroundColor: CosolaColors.error,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 140, color: Colors.white),
              const SizedBox(height: 32),
              const Text(
                'Tessera non riconosciuta',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'UID: ${widget.cardUid}',
                style: TextStyle(
                  fontSize: 22,
                  color: Colors.white.withOpacity(0.85),
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 64),
              ElevatedButton(
                onPressed: () => context.goNamed('idle'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: CosolaColors.error,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 48, vertical: 20),
                ),
                child: const Text('Indietro',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome(Employee emp) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: CosolaColors.welcomeGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.logout, size: 32),
                      onPressed: () => context.goNamed('idle'),
                      color: CosolaColors.primary,
                    ),
                    const Spacer(),
                    LiveClock(
                      color: CosolaColors.primary,
                      fontSize: 22,
                    ),
                  ],
                ),
              ),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Profilo dipendente
                      Card(
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              InitialsAvatar(
                                initials: emp.initials,
                                size: 100,
                                employeeId: emp.id,
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Benvenuto',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: CosolaColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      emp.fullName,
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.w800,
                                        color: CosolaColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: CosolaColors.accent.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        emp.role,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: CosolaColors.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => context.goNamed('catalog',
                                    queryParameters: {'empId': emp.id}),
                                icon: const Icon(Icons.shopping_cart, size: 28),
                                label: const Text(
                                  'INIZIA\nACQUISTO',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: CosolaColors.accent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.all(20),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quote di oggi
                      _buildSectionTitle('Quote di oggi'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _quotaCard(emp, ProductCategory.caldo, emp.freeCoffeesPerDay),
                          const SizedBox(width: 12),
                          _quotaCard(emp, ProductCategory.freddo, emp.freeColdDrinksPerDay),
                          const SizedBox(width: 12),
                          _quotaCard(emp, ProductCategory.snack, emp.freeSnacksPerDay),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Riepilogo consumi
                      _buildSectionTitle('I tuoi consumi'),
                      const SizedBox(height: 8),
                      _buildPeriodSelector(),
                      const SizedBox(height: 12),
                      _buildSummaryStats(),
                      const SizedBox(height: 12),
                      _buildFilterChips(),
                      const SizedBox(height: 12),
                      _buildTransactionList(),
                      const SizedBox(height: 24),

                      // Footer
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Gruppo Cosola S.r.l.',
                            style: TextStyle(
                              fontSize: 14,
                              color: CosolaColors.textSecondary,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: CosolaColors.primary,
      ),
    );
  }

  Widget _quotaCard(Employee emp, ProductCategory cat, int max) {
    return Expanded(
      child: FutureBuilder<int>(
        future: TransactionStore.countTodayInCategory(emp.id, cat),
        builder: (context, snapshot) {
          final used = snapshot.data ?? 0;
          final remaining = (max - used).clamp(0, max);
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cat.color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(cat.icon, size: 36, color: cat.color),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cat.label,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CosolaColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$remaining / $max',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: cat.color,
                    ),
                  ),
                  const Text(
                    'gratis oggi',
                    style: TextStyle(
                      fontSize: 12,
                      color: CosolaColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: [
        _periodButton('Questo mese', SummaryPeriod.month),
        const SizedBox(width: 8),
        _periodButton('Questo anno', SummaryPeriod.year),
      ],
    );
  }

  Widget _periodButton(String label, SummaryPeriod p) {
    final selected = _period == p;
    return Expanded(
      child: Material(
        color: selected ? CosolaColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: selected ? 4 : 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _period = p),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : CosolaColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryStats() {
    return Row(
      children: [
        Expanded(
          child: Card(
            color: CosolaColors.success.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.card_giftcard,
                      size: 36, color: CosolaColors.success),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$_totalFree',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: CosolaColors.success,
                        ),
                      ),
                      const Text(
                        'prodotti gratis',
                        style: TextStyle(
                          fontSize: 12,
                          color: CosolaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            color: CosolaColors.accent.withOpacity(0.1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.euro,
                      size: 36, color: CosolaColors.accent),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '€ ${_totalSpent.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: CosolaColors.accent,
                        ),
                      ),
                      const Text(
                        'spesi a pagamento',
                        style: TextStyle(
                          fontSize: 12,
                          color: CosolaColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: [
        _filterChip('Tutti', SummaryFilter.all, Icons.list),
        _filterChip('Solo gratis', SummaryFilter.free, Icons.card_giftcard,
            color: CosolaColors.success),
        _filterChip('Solo a pagamento', SummaryFilter.paid, Icons.euro,
            color: CosolaColors.accent),
      ],
    );
  }

  Widget _filterChip(String label, SummaryFilter f, IconData icon,
      {Color? color}) {
    final selected = _filter == f;
    final c = color ?? CosolaColors.primary;
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: selected ? Colors.white : c),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: selected,
      onSelected: (_) => setState(() => _filter = f),
      backgroundColor: Colors.white,
      selectedColor: c,
      labelStyle: TextStyle(
        color: selected ? Colors.white : c,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: c.withOpacity(0.3)),
      ),
    );
  }

  Widget _buildTransactionList() {
    final list = _filteredTx;
    if (list.isEmpty) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.inbox_outlined,
                  size: 48, color: CosolaColors.textSecondary.withOpacity(0.5)),
              const SizedBox(height: 12),
              Text(
                'Nessuna transazione nel periodo',
                style: TextStyle(
                  fontSize: 16,
                  color: CosolaColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: list.map((tx) => _txTile(tx)).toList(),
      ),
    );
  }

  Widget _txTile(Transaction tx) {
    final fmt = DateFormat('dd/MM HH:mm');
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tx.category.color.withOpacity(0.15),
          shape: BoxShape.circle,
        ),
        child: Icon(tx.category.icon, color: tx.category.color, size: 24),
      ),
      title: Text(
        tx.productName,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
      ),
      subtitle: Text(fmt.format(tx.timestamp)),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: tx.isFree
              ? CosolaColors.success.withOpacity(0.15)
              : CosolaColors.accent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          tx.isFree ? 'GRATIS' : '€ ${tx.amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
            color: tx.isFree ? CosolaColors.success : CosolaColors.accent,
          ),
        ),
      ),
    );
  }
}
