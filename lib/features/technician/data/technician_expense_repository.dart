import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TechnicianExpense {
  const TechnicianExpense({
    required this.id,
    required this.title,
    required this.amountPaise,
    required this.date,
    this.note = '',
  });

  final String id;
  final String title;
  final int amountPaise;
  final String date;
  final String note;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'amountPaise': amountPaise,
    'date': date,
    'note': note,
  };

  factory TechnicianExpense.fromJson(Map<String, dynamic> json) =>
      TechnicianExpense(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        amountPaise: json['amountPaise'] as int? ?? 0,
        date: json['date'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}

class TechnicianExpenseRepository {
  const TechnicianExpenseRepository();

  Future<List<TechnicianExpense>> list(String accountId) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString('technician_expenses:$accountId');
    if (raw == null) return <TechnicianExpense>[];
    try {
      final value = jsonDecode(raw);
      if (value is! List) return <TechnicianExpense>[];
      return [
        for (final row in value)
          if (row is Map<String, dynamic>) TechnicianExpense.fromJson(row),
      ];
    } on Object {
      return <TechnicianExpense>[];
    }
  }

  Future<void> save(String accountId, TechnicianExpense expense) async {
    final expenses = await list(accountId);
    final index = expenses.indexWhere((item) => item.id == expense.id);
    if (index < 0) {
      expenses.add(expense);
    } else {
      expenses[index] = expense;
    }
    await _write(accountId, expenses);
  }

  Future<void> delete(String accountId, String id) async {
    final expenses = await list(accountId);
    expenses.removeWhere((expense) => expense.id == id);
    await _write(accountId, expenses);
  }

  Future<void> _write(
    String accountId,
    List<TechnicianExpense> expenses,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'technician_expenses:$accountId',
      jsonEncode(expenses.map((expense) => expense.toJson()).toList()),
    );
  }
}
