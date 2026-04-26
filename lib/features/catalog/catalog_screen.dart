import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../data/models/employee.dart';
import '../../data/models/product.dart';
import '../../data/models/transaction.dart';
import '../../shared/widgets/live_clock.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  final String employeeId;
  const CatalogScreen({super.key, required this.employeeId});

  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  Employee? _employee;
  ProductCategory _selectedCategory = ProductCategory.caldo;

  @override
  void initState() {
    super.initState();
    _employee = MockEmployeeDb.findById(widget.employeeId);
    if (_employee == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.goNamed('idle');
      });
    }
  }

  int _maxFreeForCategory(Employee emp, ProductCategory cat) {
    switch (cat) {
      case ProductCategory.caldo:
        return emp.freeCoffeesPerDay;
      case ProductCategory.freddo:
        return emp.freeColdDrinksPerDay;
      case ProductCategory.snack:
        return emp.freeSnacksPerDay;
      default:
        return 0;
    }
  }

  Future<void> _onProductTap(Product product) async {
    if (_employee == null) return;

    // Calcola se è gratis o a pagamento
    final maxFree = _maxFreeForCategory(_employee!, product.category);
    final used = await TransactionStore.countTodayInCategory(
        _employee!.id, product.category);
    final isFree = product.category.hasFreeQuota && used < maxFree;

    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ConfirmDialog(
        product: product,
        isFree: isFree,
        remainingFree: maxFree - used,
      ),
    );

    if (confirmed == true) {
      await _registerTransaction(product, isFree);
    }
  }

  Future<void> _registerTransaction(Product product, bool isFree) async {
    final tx = Transaction(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
      employeeId: _employee!.id,
      productId: product.id,
      productName: product.name,
      category: product.category,
      amount: isFree ? 0.0 : product.price,
      isFree: isFree,
      timestamp: DateTime.now(),
    );
    await TransactionStore.add(tx);

    if (!mounted) return;
    // Mostra animazione "erogazione"
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DispenseDialog(product: product, isFree: isFree),
    );
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        setState(() {}); // refresh quote
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_employee == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final emp = _employee!;
    final products = MockProductCatalog.byCategory(_selectedCategory);

    return Scaffold(
      backgroundColor: CosolaColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
              decoration: const BoxDecoration(
                gradient: CosolaColors.backgroundGradient,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back,
                        size: 32, color: Colors.white),
                    onPressed: () => context.goNamed('welcome',
                        queryParameters: {'uid': emp.cardUid}),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Catalogo prodotti',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.7),
                        ),
                      ),
                      Text(
                        emp.fullName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const LiveClock(fontSize: 22),
                ],
              ),
            ),

            // Tabs categorie
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ProductCategory.values
                      .map((c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _categoryTab(c),
                          ))
                      .toList(),
                ),
              ),
            ),
            const Divider(height: 1),

            // Grid prodotti
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: products.length,
                itemBuilder: (context, idx) =>
                    _productCard(products[idx], emp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryTab(ProductCategory c) {
    final selected = _selectedCategory == c;
    return Material(
      color: selected ? c.color : Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: selected ? 4 : 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => setState(() => _selectedCategory = c),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.color, width: selected ? 0 : 2),
          ),
          child: Row(
            children: [
              Icon(c.icon,
                  color: selected ? Colors.white : c.color, size: 24),
              const SizedBox(width: 8),
              Text(
                c.label,
                style: TextStyle(
                  color: selected ? Colors.white : c.color,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productCard(Product p, Employee emp) {
    final maxFree = _maxFreeForCategory(emp, p.category);
    return FutureBuilder<int>(
      future: TransactionStore.countTodayInCategory(emp.id, p.category),
      builder: (context, snapshot) {
        final used = snapshot.data ?? 0;
        final isFree = p.category.hasFreeQuota && used < maxFree;
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: 3,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _onProductTap(p),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: p.category.color.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(p.icon,
                            size: 48, color: p.category.color),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isFree
                          ? CosolaColors.success.withOpacity(0.15)
                          : CosolaColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isFree ? 'GRATIS' : '€ ${p.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: isFree
                            ? CosolaColors.success
                            : CosolaColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  final Product product;
  final bool isFree;
  final int remainingFree;

  const _ConfirmDialog({
    required this.product,
    required this.isFree,
    required this.remainingFree,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        padding: const EdgeInsets.all(32),
        constraints: const BoxConstraints(maxWidth: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: product.category.color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(product.icon,
                  size: 80, color: product.category.color),
            ),
            const SizedBox(height: 24),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: isFree
                    ? CosolaColors.success
                    : CosolaColors.accent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                isFree
                    ? 'GRATIS'
                    : '€ ${product.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (isFree)
              Text(
                'Rientra nelle quote gratis di oggi (rimangono ${remainingFree - 1} dopo questo)',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: CosolaColors.textSecondary,
                ),
              )
            else if (product.category.hasFreeQuota)
              const Text(
                'Hai esaurito le quote gratis di questa categoria.\nL\'importo verrà addebitato.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: CosolaColors.error,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              const Text(
                'Questo prodotto è sempre a pagamento.\nL\'importo verrà addebitato.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: CosolaColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      side: const BorderSide(
                          color: CosolaColors.textSecondary, width: 2),
                    ),
                    child: const Text(
                      'ANNULLA',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: CosolaColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isFree ? CosolaColors.success : CosolaColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      isFree ? 'CONFERMA' : 'OK, ACCETTO',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DispenseDialog extends StatelessWidget {
  final Product product;
  final bool isFree;

  const _DispenseDialog({required this.product, required this.isFree});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle,
                size: 100, color: CosolaColors.success),
            const SizedBox(height: 24),
            const Text(
              'Erogazione in corso',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 20,
                color: CosolaColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFree ? 'GRATIS' : '€ ${product.price.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: isFree ? CosolaColors.success : CosolaColors.accent,
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(
              valueColor:
                  AlwaysStoppedAnimation<Color>(CosolaColors.accent),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ritira il prodotto',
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
}
