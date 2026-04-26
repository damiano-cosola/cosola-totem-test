import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/colors.dart';
import '../../data/models/employee.dart';
import '../../shared/widgets/live_clock.dart';

class PasswordScreen extends ConsumerStatefulWidget {
  final String matricola;
  const PasswordScreen({super.key, required this.matricola});

  @override
  ConsumerState<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends ConsumerState<PasswordScreen> {
  String _input = '';
  String? _error;
  int _attempts = 0;
  Employee? _employee;

  @override
  void initState() {
    super.initState();
    _employee = MockEmployeeDb.findByMatricola(widget.matricola);
    // Se non trovato torna a idle
    if (_employee == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.goNamed('idle');
      });
    }
  }

  void _onKeyTap(String key) {
    if (_input.length >= 6) return;
    setState(() {
      _input += key;
      _error = null;
    });
  }

  void _onBackspace() {
    if (_input.isEmpty) return;
    setState(() {
      _input = _input.substring(0, _input.length - 1);
      _error = null;
    });
  }

  void _onConfirm() {
    if (_employee == null || _input.isEmpty) return;
    if (_input == _employee!.password) {
      // OK → vai al welcome
      context.goNamed('welcome',
          queryParameters: {'uid': _employee!.cardUid});
    } else {
      setState(() {
        _attempts++;
        _error = _attempts >= 3
            ? 'Troppi tentativi. Torna alla schermata iniziale.'
            : 'Password errata (tentativo $_attempts/3)';
        _input = '';
      });
      if (_attempts >= 3) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) context.goNamed('idle');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_employee == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: CosolaColors.backgroundGradient),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 16,
                right: 24,
                child: const LiveClock(fontSize: 24),
              ),
              Padding(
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
                            onPressed: () => context.goNamed('idle'),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Ciao ${_employee!.fullName.split(' ').first}',
                            style: const TextStyle(
                              fontSize: 28,
                              color: Colors.white70,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Inserisci password',
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Codice di sicurezza',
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
                                color: _error != null
                                    ? CosolaColors.error
                                    : Colors.white.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              _input.isEmpty
                                  ? '• • • •'
                                  : '*' * _input.length,
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w700,
                                color: _input.isEmpty
                                    ? Colors.white.withOpacity(0.3)
                                    : Colors.white,
                                letterSpacing: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: CosolaColors.error, size: 24),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: CosolaColors.error,
                                      fontWeight: FontWeight.w500,
                                    ),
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
              ),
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
              onTap: _onConfirm, color: CosolaColors.accent),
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
