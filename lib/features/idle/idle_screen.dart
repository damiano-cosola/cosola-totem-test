import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../data/services/nfc_service.dart';
import '../../data/models/employee.dart';
import '../../shared/widgets/live_clock.dart';

class IdleScreen extends ConsumerStatefulWidget {
  const IdleScreen({super.key});

  @override
  ConsumerState<IdleScreen> createState() => _IdleScreenState();
}

class _IdleScreenState extends ConsumerState<IdleScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  String? _errorMessage;
  bool _nfcAvailable = false;
  bool _showKeypad = false;
  String _matricolaInput = '';
  String? _matricolaError;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _initNfc();
  }

  Future<void> _initNfc() async {
    final available = await NfcService.isAvailable();
    if (!mounted) return;
    setState(() => _nfcAvailable = available);
    if (available) _startListening();
  }

  void _startListening() {
    NfcService.startReading(
      onCardRead: (uid) {
        if (!mounted) return;
        context.goNamed('welcome', queryParameters: {'uid': uid});
      },
      onError: (error) {
        if (!mounted) return;
        setState(() => _errorMessage = error);
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() => _errorMessage = null);
            _startListening();
          }
        });
      },
    );
  }

  /// Simula la lettura della tessera di Damiano (per test su tablet senza NFC)
  void _simulateNfcRead() {
    context.goNamed('welcome', queryParameters: {'uid': '04A1B2C3'});
  }

  @override
  void dispose() {
    _pulseController.dispose();
    NfcService.stopReading();
    super.dispose();
  }

  void _onKeyTap(String key) {
    if (_matricolaInput.length >= 6) return;
    setState(() {
      _matricolaInput += key;
      _matricolaError = null;
    });
  }

  void _onBackspace() {
    if (_matricolaInput.isEmpty) return;
    setState(() {
      _matricolaInput =
          _matricolaInput.substring(0, _matricolaInput.length - 1);
      _matricolaError = null;
    });
  }

  void _onConfirmMatricola() {
    if (_matricolaInput.isEmpty) return;
    final emp = MockEmployeeDb.findByMatricola(_matricolaInput);
    if (emp == null) {
      setState(() => _matricolaError = 'Matricola non riconosciuta');
      return;
    }
    // Va alla schermata password
    context.goNamed('password', queryParameters: {'matricola': _matricolaInput});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: CosolaColors.backgroundGradient),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorazione sfondo
              Positioned(
                top: -100,
                right: -100,
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CosolaColors.accent.withOpacity(0.15),
                  ),
                ),
              ),
              Positioned(
                bottom: -150,
                left: -100,
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CosolaColors.accent.withOpacity(0.08),
                  ),
                ),
              ),

              // Header con orologio
              Positioned(
                top: 16,
                right: 24,
                child: const LiveClock(fontSize: 24),
              ),

              // Contenuto principale
              _showKeypad ? _buildKeypadView() : _buildIdleView(),

              // Footer
              Positioned(
                bottom: 16,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Gruppo Cosola S.r.l.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.6),
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIdleView() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: const Text(
                'GRUPPO COSOLA',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 6,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'TOTEM DISTRIBUTORE',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 48),

            // Due tasti grandi affiancati: NFC + Matricola
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _bigActionButton(
                  icon: Icons.contactless,
                  iconSize: 80,
                  label: _nfcAvailable
                      ? 'AVVICINA TESSERA'
                      : 'TESSERA NFC',
                  subtitle: _nfcAvailable
                      ? 'Tocca il retro del tablet'
                      : '(simulazione - tap qui)',
                  color: CosolaColors.accent,
                  onTap: _nfcAvailable ? null : _simulateNfcRead,
                  pulse: true,
                ),
                const SizedBox(width: 32),
                _bigActionButton(
                  icon: Icons.dialpad,
                  iconSize: 80,
                  label: 'MATRICOLA',
                  subtitle: 'Inserisci il tuo codice',
                  color: CosolaColors.success,
                  onTap: () => setState(() => _showKeypad = true),
                ),
              ],
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: CosolaColors.error.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _bigActionButton({
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required VoidCallback? onTap,
    double iconSize = 60,
    bool pulse = false,
  }) {
    final widget = Material(
      color: color,
      borderRadius: BorderRadius.circular(28),
      elevation: 12,
      shadowColor: color.withOpacity(0.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Container(
          width: 320,
          height: 280,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: iconSize, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.85),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );

    if (pulse) {
      return ScaleTransition(
        scale: Tween<double>(begin: 0.97, end: 1.03).animate(
          CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
        ),
        child: widget,
      );
    }
    return widget;
  }

  Widget _buildKeypadView() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 80, 32, 60),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back,
                      size: 32, color: Colors.white),
                  onPressed: () => setState(() {
                    _showKeypad = false;
                    _matricolaInput = '';
                    _matricolaError = null;
                  }),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Inserisci matricola',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Codice di 4 cifre',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _matricolaError != null
                          ? CosolaColors.error
                          : Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    _matricolaInput.isEmpty ? '• • • •' : _matricolaInput,
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.w700,
                      color: _matricolaInput.isEmpty
                          ? Colors.white.withOpacity(0.3)
                          : Colors.white,
                      letterSpacing: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                if (_matricolaError != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: CosolaColors.error, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        _matricolaError!,
                        style: const TextStyle(
                          fontSize: 18,
                          color: CosolaColors.error,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 32),
          Expanded(child: _buildKeypad()),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(children: [
          _keypadButton('1'),
          _keypadButton('2'),
          _keypadButton('3')
        ]),
        Row(children: [
          _keypadButton('4'),
          _keypadButton('5'),
          _keypadButton('6')
        ]),
        Row(children: [
          _keypadButton('7'),
          _keypadButton('8'),
          _keypadButton('9')
        ]),
        Row(children: [
          _keypadButton('⌫',
              onTap: _onBackspace, color: Colors.white.withOpacity(0.2)),
          _keypadButton('0'),
          _keypadButton('✓',
              onTap: _onConfirmMatricola, color: CosolaColors.accent),
        ]),
      ],
    );
  }

  Widget _keypadButton(String label, {VoidCallback? onTap, Color? color}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: color ?? Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          elevation: 4,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap ?? () => _onKeyTap(label),
            child: Container(
              height: 90,
              alignment: Alignment.center,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
