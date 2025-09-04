import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'database.dart';

final dbProvider = Provider<AppDb>((ref) => AppDb());

final debtRepoProvider = Provider<DebtRepo>((ref) {
  final db = ref.watch(dbProvider);
  return DebtRepo(db);
});

class DebtRepo {
  final AppDb db;

  DebtRepo(this.db);

  Future<int> addContact(String name, {String? phone, String? note}) async {
    final database = await db.database;
    return await database.insert('contacts', {
      'name': name,
      'phone': phone,
      'note': note,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<int> addDebt({
    required int contactId,
    required double amount,
    required String type,
    String? description,
    String currency = 'USD',
  }) async {
    final database = await db.database;
    return await database.insert('debts', {
      'contactId': contactId,
      'amount': amount,
      'type': type,
      'description': description,
      'currency': currency,
      'isSettled': 0,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<List<DebtWithContact>> getAllDebts() async {
    final database = await db.database;
    final results = await database.rawQuery('''
      SELECT d.*, c.name as contact_name, c.phone as contact_phone, 
             c.note as contact_note, c.createdAt as contact_createdAt
      FROM debts d
      LEFT JOIN contacts c ON d.contactId = c.id
      ORDER BY d.createdAt DESC
    ''');

    return results.map((row) {
      final debt = Debt.fromMap({
        'id': row['id'],
        'contactId': row['contactId'],
        'amount': row['amount'],
        'type': row['type'],
        'description': row['description'],
        'currency': row['currency'],
        'isSettled': row['isSettled'],
        'createdAt': row['createdAt'],
        'settledAt': row['settledAt'],
      });

      final contact = Contact.fromMap({
        'id': row['contactId'],
        'name': row['contact_name'],
        'phone': row['contact_phone'],
        'note': row['contact_note'],
        'createdAt': row['contact_createdAt'],
      });

      return DebtWithContact(debt: debt, contact: contact);
    }).toList();
  }

  Future<List<Debt>> getDebtsByType(String type) async {
    final database = await db.database;
    final results = await database.query(
      'debts',
      where: 'type = ?',
      whereArgs: [type],
    );

    return results.map((map) => Debt.fromMap(map)).toList();
  }

  Future<double> getTotalByType(String type) async {
    final database = await db.database;
    final result = await database.rawQuery('''
      SELECT SUM(amount) as total
      FROM debts
      WHERE type = ? AND isSettled = 0
    ''', [type]);

    return (result.first['total'] as double?) ?? 0.0;
  }

  Future<void> settleDebt(int debtId) async {
    final database = await db.database;
    await database.update(
      'debts',
      {
        'isSettled': 1,
        'settledAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [debtId],
    );
  }
}
