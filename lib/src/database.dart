import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class Contact {
  final int? id;
  final String name;
  final String? phone;
  final String? note;
  final DateTime createdAt;

  Contact({
    this.id,
    required this.name,
    this.phone,
    this.note,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}

class Debt {
  final int? id;
  final int contactId;
  final double amount;
  final String type; // 'owe' or 'owed'
  final String? description;
  final String currency;
  final bool isSettled;
  final DateTime createdAt;
  final DateTime? settledAt;

  Debt({
    this.id,
    required this.contactId,
    required this.amount,
    required this.type,
    this.description,
    this.currency = 'USD',
    this.isSettled = false,
    DateTime? createdAt,
    this.settledAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'contactId': contactId,
      'amount': amount,
      'type': type,
      'description': description,
      'currency': currency,
      'isSettled': isSettled ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'settledAt': settledAt?.toIso8601String(),
    };
  }

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      id: map['id'],
      contactId: map['contactId'],
      amount: map['amount'].toDouble(),
      type: map['type'],
      description: map['description'],
      currency: map['currency'] ?? 'USD',
      isSettled: map['isSettled'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      settledAt: map['settledAt'] != null ? DateTime.parse(map['settledAt']) : null,
    );
  }
}

class DebtWithContact {
  final Debt debt;
  final Contact contact;

  DebtWithContact({required this.debt, required this.contact});
  
  String get contactName => contact.name;
}

class AppDb {
  static final AppDb _instance = AppDb._internal();
  factory AppDb() => _instance;
  AppDb._internal();

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'ledger.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        note TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        contactId INTEGER NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        description TEXT,
        currency TEXT DEFAULT 'USD',
        isSettled INTEGER DEFAULT 0,
        createdAt TEXT NOT NULL,
        settledAt TEXT,
        FOREIGN KEY (contactId) REFERENCES contacts (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        debtId INTEGER NOT NULL,
        paidAmount REAL NOT NULL,
        paidAt TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (debtId) REFERENCES debts (id)
      )
    ''');
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
