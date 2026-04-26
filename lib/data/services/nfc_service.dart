import 'dart:async';
import 'dart:typed_data';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:logger/logger.dart';

/// Servizio per lettura tessere NFC (MIFARE Classic 1K).
/// Estrae solo l'UID, sufficiente per l'identificazione del dipendente.
class NfcService {
  static final _logger = Logger();

  /// Verifica se l'NFC è disponibile e attivo.
  static Future<bool> isAvailable() async {
    try {
      return await NfcManager.instance.isAvailable();
    } catch (e) {
      _logger.e('NFC non disponibile: $e');
      return false;
    }
  }

  /// Avvia la sessione di lettura NFC.
  /// [onCardRead] viene chiamato con l'UID esadecimale alla prima tessera letta.
  /// La sessione si interrompe dopo la prima lettura (chiamare di nuovo per leggere altre).
  static Future<void> startReading({
    required void Function(String cardUid) onCardRead,
    required void Function(String error) onError,
  }) async {
    try {
      await NfcManager.instance.startSession(
        onDiscovered: (NfcTag tag) async {
          try {
            final uid = _extractUid(tag);
            if (uid == null) {
              onError('Tessera non riconosciuta (UID non leggibile)');
              return;
            }
            _logger.i('Tessera letta - UID: $uid');
            onCardRead(uid);
          } catch (e) {
            _logger.e('Errore lettura tessera: $e');
            onError('Errore lettura: ${e.toString()}');
          } finally {
            // Stoppiamo dopo la prima lettura - verrà riattivato dalla schermata Idle
            await NfcManager.instance.stopSession();
          }
        },
        onError: (error) async {
          _logger.e('Sessione NFC errore: ${error.message}');
          onError(error.message);
        },
      );
    } catch (e) {
      _logger.e('Impossibile avviare sessione NFC: $e');
      onError('Impossibile avviare lettore NFC');
    }
  }

  /// Stoppa la sessione NFC corrente.
  static Future<void> stopReading() async {
    try {
      await NfcManager.instance.stopSession();
    } catch (e) {
      _logger.w('Errore stop sessione: $e');
    }
  }

  /// Estrae l'UID dal tag NFC.
  /// Funziona con MIFARE Classic, NTAG, ISO14443-A in generale.
  static String? _extractUid(NfcTag tag) {
    final data = tag.data;

    // Android: NfcA contiene l'identifier
    final nfca = data['nfca'] as Map<String, dynamic>?;
    if (nfca != null) {
      final identifier = nfca['identifier'];
      if (identifier is List<int>) {
        return _bytesToHex(Uint8List.fromList(identifier));
      }
    }

    // Fallback: alcune tessere espongono UID via mifareclassic direttamente
    final mifare = data['mifareclassic'] as Map<String, dynamic>?;
    if (mifare != null) {
      final identifier = mifare['identifier'];
      if (identifier is List<int>) {
        return _bytesToHex(Uint8List.fromList(identifier));
      }
    }

    return null;
  }

  static String _bytesToHex(Uint8List bytes) {
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join('')
        .toUpperCase();
  }
}
