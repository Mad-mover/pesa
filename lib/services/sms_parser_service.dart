import '../models/transaction.dart';

/// M-Pesa SMS Parser Service
/// Parses standard Safaricom M-Pesa SMS messages into structured data
class SmsParserService {
  static final SmsParserService _instance = SmsParserService._internal();
  factory SmsParserService() => _instance;
  SmsParserService._internal();

  // M-Pesa SMS patterns
  // e.g. "QAB7X2K confirmed. Ksh1,200 sent to JOHN DOE 0712345678 on 3/4/26 at 10:30 AM"
  // e.g. "QAB7X2K confirmed on 3/4/26 at 8:00 AM. You have received Ksh500 from JANE DOE 0722222222."
  // e.g. "You bought Ksh100 of airtime on 3/4/26 at..."
  // e.g. "Your M-PESA balance is Ksh12,345.00 on 3/4/26 at..."

  static final _sentPattern = RegExp(
    r'([A-Z0-9]{10})\s+confirmed\.\s+Ksh([\d,]+(?:\.\d{2})?)\s+sent to\s+(.+?)\s+(?:(\d{9,12})\s+)?on\s+(\d+\/\d+\/\d+)\s+at\s+(\d+:\d+\s+[AP]M)(?:.*?M-PESA balance is Ksh([\d,]+(?:\.\d{2})?))?',
    caseSensitive: false,
  );

  static final _receivedPattern = RegExp(
    r'([A-Z0-9]{10})\s+confirmed on\s+(\d+\/\d+\/\d+)\s+at\s+(\d+:\d+\s+[AP]M)\.\s+You have received Ksh([\d,]+(?:\.\d{2})?)\s+from\s+(.+?)\s+(\d{9,12})?(?:.*?M-PESA balance is Ksh([\d,]+(?:\.\d{2})?))?',
    caseSensitive: false,
  );

  static final _withdrawalPattern = RegExp(
    r'([A-Z0-9]{10})\s+confirmed\.\s+Ksh([\d,]+(?:\.\d{2})?)\s+withdrawn from\s+.*?on\s+(\d+\/\d+\/\d+)\s+at\s+(\d+:\d+\s+[AP]M)(?:.*?M-PESA balance is Ksh([\d,]+(?:\.\d{2})?))?',
    caseSensitive: false,
  );

  static final _airtimePattern = RegExp(
    r'You bought Ksh([\d,]+(?:\.\d{2})?)\s+of airtime\s+on\s+(\d+\/\d+\/\d+)',
    caseSensitive: false,
  );



  /// Parse an M-Pesa SMS string into a [ParsedSms] result.
  /// Returns null if the SMS cannot be recognized.
  ParsedSms? parse(String sms) {
    final cleaned = sms.trim();

    // Try each pattern in order
    final sentMatch = _sentPattern.firstMatch(cleaned);
    if (sentMatch != null) {
      return ParsedSms(
        ref: sentMatch.group(1) ?? '',
        amount: _parseAmount(sentMatch.group(2) ?? '0'),
        description: 'Sent to ${sentMatch.group(3)?.trim() ?? 'Unknown'}',
        recipient: sentMatch.group(3)?.trim(),
        date: _parseDate(sentMatch.group(5) ?? '', sentMatch.group(6) ?? ''),
        type: TransactionType.expense,
        category: TransactionCategory.mpesa,
        balanceAfter: sentMatch.group(7) != null
            ? _parseAmount(sentMatch.group(7)!)
            : null,
      );
    }

    final receivedMatch = _receivedPattern.firstMatch(cleaned);
    if (receivedMatch != null) {
      return ParsedSms(
        ref: receivedMatch.group(1) ?? '',
        amount: _parseAmount(receivedMatch.group(4) ?? '0'),
        description: 'Received from ${receivedMatch.group(5)?.trim() ?? 'Unknown'}',
        recipient: receivedMatch.group(5)?.trim(),
        date: _parseDate(receivedMatch.group(2) ?? '', receivedMatch.group(3) ?? ''),
        type: TransactionType.income,
        category: TransactionCategory.mpesa,
        balanceAfter: receivedMatch.group(7) != null
            ? _parseAmount(receivedMatch.group(7)!)
            : null,
      );
    }

    final withdrawalMatch = _withdrawalPattern.firstMatch(cleaned);
    if (withdrawalMatch != null) {
      return ParsedSms(
        ref: withdrawalMatch.group(1) ?? '',
        amount: _parseAmount(withdrawalMatch.group(2) ?? '0'),
        description: 'M-Pesa Withdrawal',
        date: _parseDate(withdrawalMatch.group(3) ?? '', withdrawalMatch.group(4) ?? ''),
        type: TransactionType.expense,
        category: TransactionCategory.mpesa,
        balanceAfter: withdrawalMatch.group(5) != null
            ? _parseAmount(withdrawalMatch.group(5)!)
            : null,
      );
    }

    final airtimeMatch = _airtimePattern.firstMatch(cleaned);
    if (airtimeMatch != null) {
      return ParsedSms(
        ref: '',
        amount: _parseAmount(airtimeMatch.group(1) ?? '0'),
        description: 'Airtime Purchase',
        date: _parseDate(airtimeMatch.group(2) ?? '', ''),
        type: TransactionType.expense,
        category: TransactionCategory.bills,
      );
    }

    return null;
  }

  double _parseAmount(String raw) {
    return double.tryParse(raw.replaceAll(',', '')) ?? 0.0;
  }

  DateTime _parseDate(String dateStr, String timeStr) {
    try {
      final parts = dateStr.split('/');
      if (parts.length < 3) return DateTime.now();
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final year = int.parse(parts[2]) + (parts[2].length == 2 ? 2000 : 0);
      int hour = 0, minute = 0;

      if (timeStr.isNotEmpty) {
        final timeParts = timeStr.split(':');
        hour = int.tryParse(timeParts[0]) ?? 0;
        final minuteWithAm = timeParts[1].split(' ');
        minute = int.tryParse(minuteWithAm[0]) ?? 0;
        if (minuteWithAm.length > 1 && minuteWithAm[1].toUpperCase() == 'PM') {
          if (hour != 12) hour += 12;
        } else if (minuteWithAm.length > 1 &&
            minuteWithAm[1].toUpperCase() == 'AM' &&
            hour == 12) {
          hour = 0;
        }
      }

      return DateTime(year, month, day, hour, minute);
    } catch (e) {
      return DateTime.now();
    }
  }
}

class ParsedSms {
  final String ref;
  final double amount;
  final String description;
  final String? recipient;
  final DateTime date;
  final TransactionType type;
  final TransactionCategory category;
  final double? balanceAfter;

  const ParsedSms({
    required this.ref,
    required this.amount,
    required this.description,
    this.recipient,
    required this.date,
    required this.type,
    required this.category,
    this.balanceAfter,
  });
}
