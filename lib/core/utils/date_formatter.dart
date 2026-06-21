import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

/// Formatação e conversão segura de datas.
///
/// Centraliza o uso do `intl` e a conversão de [Timestamp] do Firestore,
/// evitando crashes quando os dados vêm nulos ou em formatos inesperados.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _dayMonthYear = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _monthYear = DateFormat("MMMM 'de' yyyy", 'pt_BR');

  /// Ex.: 17/06/2026.
  static String dayMonthYear(DateTime? date) {
    if (date == null) return '—';
    return _dayMonthYear.format(date);
  }

  /// Ex.: junho de 2026.
  static String monthYear(DateTime? date) {
    if (date == null) return '—';
    return _monthYear.format(date);
  }

  /// Converte um valor vindo do Firestore em [DateTime] de forma segura.
  ///
  /// Aceita [Timestamp], [DateTime], milissegundos (int) ou String ISO-8601.
  static DateTime? fromFirestore(Object? value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  /// Converte [DateTime] em [Timestamp] do Firestore (ou null).
  static Timestamp? toFirestore(DateTime? date) {
    return date == null ? null : Timestamp.fromDate(date);
  }
}
