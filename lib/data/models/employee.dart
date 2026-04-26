/// Modello dipendente Cosola
class Employee {
  final String id;
  final String cardUid;
  final String matricola;
  final String password; // 4 cifre, richiesta solo se accesso via matricola
  final String fullName;
  final String role;
  final bool active;

  final int freeCoffeesPerDay;
  final int freeColdDrinksPerDay;
  final int freeSnacksPerDay;

  const Employee({
    required this.id,
    required this.cardUid,
    required this.matricola,
    required this.password,
    required this.fullName,
    required this.role,
    this.active = true,
    this.freeCoffeesPerDay = 2,
    this.freeColdDrinksPerDay = 1,
    this.freeSnacksPerDay = 1,
  });

  /// Iniziali per avatar (es. "Damiano Cosola" → "DC")
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class MockEmployeeDb {
  static final List<Employee> _employees = [
    const Employee(
      id: 'emp-001',
      cardUid: '04A1B2C3',
      matricola: '2222',
      password: '1234',
      fullName: 'Damiano Cosola',
      role: 'Amministratore',
    ),
    const Employee(
      id: 'emp-002',
      cardUid: '04D4E5F6',
      matricola: '1001',
      password: '0001',
      fullName: 'Mario Rossi',
      role: 'Elettricista',
    ),
    const Employee(
      id: 'emp-003',
      cardUid: '04123456',
      matricola: '1002',
      password: '0002',
      fullName: 'Luigi Bianchi',
      role: 'Capocantiere',
    ),
    const Employee(
      id: 'emp-004',
      cardUid: '04AABBCC',
      matricola: '1003',
      password: '0003',
      fullName: 'Giulia Verdi',
      role: 'Amministrazione',
    ),
  ];

  static Employee? findByCardUid(String uid) {
    try {
      return _employees.firstWhere(
        (e) => e.cardUid.toUpperCase() == uid.toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  static Employee? findByMatricola(String matricola) {
    try {
      return _employees.firstWhere((e) => e.matricola == matricola.trim());
    } catch (_) {
      return null;
    }
  }

  static Employee? findById(String id) {
    try {
      return _employees.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<Employee> all() => List.unmodifiable(_employees);
}
