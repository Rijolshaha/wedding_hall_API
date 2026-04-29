// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
//  Core Utilities â€” Farg'ona To'yxonalar
//  Mirrors src/lib/utils.ts from React project
// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final _priceFormat = NumberFormat('#,###', 'uz_UZ');

  /// "5 500 000 so'm" â€” same as formatPrice() in React
  static String price(int uzs) =>
      '${_priceFormat.format(uzs).replaceAll(',', ' ')} so\'m';

  /// Short price: "5.5M so'm"
  static String priceShort(int uzs) {
    if (uzs >= 1000000) {
      return '${(uzs / 1000000).toStringAsFixed(1)}M so\'m';
    }
    return price(uzs);
  }

  /// "15 aprel, 2026"
  static String date(DateTime dt) =>
      DateFormat('d MMMM, yyyy', 'uz').format(dt);

  /// "15 aprel"
  static String dateShort(DateTime dt) =>
      DateFormat('d MMM', 'uz').format(dt);

  /// "10:30"
  static String time(DateTime dt) => DateFormat('HH:mm').format(dt);

  /// "2 kun oldin", "1 oy oldin" etc.
  static String timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 30) return '${(diff.inDays / 30).floor()} oy oldin';
    if (diff.inDays > 0) return '${diff.inDays} kun oldin';
    if (diff.inHours > 0) return '${diff.inHours} soat oldin';
    if (diff.inMinutes > 0) return '${diff.inMinutes} daqiqa oldin';
    return 'Hozirgina';
  }

  /// Phone number: "+998 90 123 45 67"
  static String phone(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.length == 12 && digits.startsWith('998')) {
      return '+${digits.substring(0, 3)} ${digits.substring(3, 5)} '
          '${digits.substring(5, 8)} ${digits.substring(8, 10)} '
          '${digits.substring(10)}';
    }
    return raw;
  }

  /// "450 â€“ 1000 mehmon"
  static String capacity(int min, int max) => '$min â€“ $max mehmon';

  /// Rating: "4.7 â˜…"
  static String rating(double r) => '${r.toStringAsFixed(1)} â˜…';

  /// Booking status label in Uzbek
  static String bookingStatus(String status) {
    switch (status) {
      case 'pending':   return 'Kutilmoqda';
      case 'confirmed': return 'Tasdiqlangan';
      case 'cancelled': return 'Bekor qilingan';
      case 'completed': return 'Tugatilgan';
      default:          return status;
    }
  }

  /// Avatar initials from full name: "Alijon Valiyev" â†’ "AV"
  static String initials(String fullName) {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
  }
}

// â”€â”€ Validators (same rules as Joi in backend) â”€
class AppValidators {
  AppValidators._();

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'Telefon raqami kiritilmagan';
    final digits = value.replaceAll(RegExp(r'[^\d]'), '');
    // Accept 9 digits (without +998) or 12 digits (with 998)
    if (digits.length != 9 && digits.length != 12) {
      return "To'g'ri telefon raqam kiriting (9 ta raqam)";
    }
    return null;
  }

  static String? password(String? value, {int minLength = 8}) {
    if (value == null || value.isEmpty) return 'Parol kiritilmagan';
    if (value.length < minLength) return 'Parol kamida $minLength belgidan iborat bo\'lishi kerak';
    if (minLength >= 8) {
      if (!value.contains(RegExp(r'[A-Z]'))) return 'Parolda kamida 1 ta katta harf bo\'lishi kerak';
      if (!value.contains(RegExp(r'[0-9]'))) return 'Parolda kamida 1 ta raqam bo\'lishi kerak';
    }
    return null;
  }

  static String? required(String? value, {String field = 'Maydon'}) {
    if (value == null || value.trim().isEmpty) return '$field kiritilmagan';
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ism kiritilmagan';
    if (value.trim().length < 3) return 'Ism kamida 3 ta belgidan iborat bo\'lishi kerak';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Parolni tasdiqlang';
    if (value != original) return 'Parollar mos kelmayapti';
    return null;
  }

  static String? positiveNumber(String? value, {String field = 'Qiymat'}) {
    if (value == null || value.isEmpty) return '$field kiritilmagan';
    final n = int.tryParse(value.replaceAll(' ', ''));
    if (n == null || n <= 0) return '$field musbat son bo\'lishi kerak';
    return null;
  }

  static String? latitude(String? value) {
    if (value == null || value.isEmpty) return 'Kenglik kiritilmagan';
    final d = double.tryParse(value);
    if (d == null || d < 37 || d > 43) {
      return "Farg'ona viloyati koordinatasini kiriting (37â€“43)";
    }
    return null;
  }

  static String? longitude(String? value) {
    if (value == null || value.isEmpty) return 'Uzunlik kiritilmagan';
    final d = double.tryParse(value);
    if (d == null || d < 60 || d > 75) {
      return "Farg'ona viloyati koordinatasini kiriting (60â€“75)";
    }
    return null;
  }
}

// â”€â”€ Yandex Maps URL helper â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class MapUtils {
  MapUtils._();

  static String yandexDeepLink(double lat, double lng) =>
      'yandexmaps://maps.yandex.ru/?ll=$lng,$lat&z=16&pt=$lng,$lat,pm2rdm';

  static String yandexWebLink(double lat, double lng) =>
      'https://yandex.uz/maps/?ll=$lng,$lat&z=16&pt=$lng,$lat';

  // Static map image from Yandex (use in venue detail map preview)
  static String staticMapUrl(double lat, double lng,
          {int width = 600, int height = 300, int zoom = 15}) =>
      'https://static-maps.yandex.ru/1.x/?ll=$lng,$lat&z=$zoom'
      '&l=map&size=$width,$height&pt=$lng,$lat,pm2rdm';
}

// â”€â”€ Phone launch helper â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class PhoneUtils {
  PhoneUtils._();
  static String telUri(String phone) =>
      'tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}';
}

// â”€â”€ Service icons mapping â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
// Maps service name to Material icon codepoint.
// Used in venue detail services grid.
const Map<String, int> serviceIconMap = {
  'Parking':       0xe558, // Icons.local_parking_rounded
  'WiFi':          0xe63e, // Icons.wifi_rounded
  'Musiqa':        0xe405, // Icons.music_note_rounded
  'Foto/Video':    0xe412, // Icons.camera_alt_rounded
  'Dekoratsiya':   0xe903, // Icons.auto_awesome_rounded
  'Konditsioner':  0xe1a7, // Icons.ac_unit_rounded
  'Generator':     0xe90d, // Icons.bolt_rounded
  'Karaoke':       0xe31d, // Icons.mic_rounded
  'Yashil hudud':  0xe56d, // Icons.park_rounded
  'VIP zal':       0xe8d8, // Icons.star_rounded
};

// â”€â”€ District list (same as React DISTRICTS) â”€â”€â”€
const List<String> kDistricts = [
  "Farg'ona",
  "Oltiariq",
  "Quva",
  "Rishton",
  "Qo'qon",
  "Marg'ilon",
  "Beshariq",
  "O'zbekiston",
  "Dang'ara",
  "Yozyovon",
];

// â”€â”€ Services list (same as React SERVICES) â”€â”€â”€â”€
const List<String> kServices = [
  "Parking",
  "WiFi",
  "Musiqa",
  "Foto/Video",
  "Dekoratsiya",
  "Konditsioner",
  "Generator",
  "Karaoke",
  "Yashil hudud",
  "VIP zal",
];

// â”€â”€ Time slots (same as backend) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const List<String> kTimeSlots = [
  '10:00-15:00',
  '15:00-20:00',
  '18:00-23:00',
  '20:00-01:00',
];

// â”€â”€ Sort options â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
const List<Map<String, String>> kVenueSortOptions = [
  {'label': 'Reyting (yuqoridan past)', 'value': 'rating'},
  {'label': "Narx (arzondan qimmat)",   'value': 'price_asc'},
  {'label': "Narx (qimmatdan arzon)",   'value': 'price_desc'},
  {'label': "Sig'im (kattadan kichik)", 'value': 'capacity'},
  {'label': "Yangi qo'shilgan",         'value': 'newest'},
  {'label': "Eng mashhur",              'value': 'bookings'},
];

