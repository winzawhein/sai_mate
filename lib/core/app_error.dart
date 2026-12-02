import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AppErrorMessage {
  static String from(Object error) {
    if (error is FormatException) return error.message.toString();
    if (error is AuthException) return error.message;
    if (error is PlatformException && error.code == 'channel-error') {
      return 'ပုံရွေးစနစ် စတင်၍မရသေးပါ။ App ကိုပိတ်ပြီး ပြန်ဖွင့်ပါ။';
    }
    if (error is PostgrestException) {
      final message = error.message.toLowerCase();
      if (message.contains('insufficient stock')) {
        return 'ပစ္စည်းလက်ကျန် မလုံလောက်ပါ။ လက်ကျန်ပမာဏကို စစ်ဆေးပါ။';
      }
      if (error.code == '23505' && message.contains('sku')) {
        return 'ဤ SKU နံပါတ်ကို အသုံးပြုပြီးသား ဖြစ်ပါသည်။';
      }
      if (error.code == 'PGRST202') {
        return 'Supabase လုပ်ဆောင်ချက် မပြည့်စုံသေးပါ။ Database setup ကို စစ်ဆေးပါ။';
      }
      return 'အချက်အလက် သိမ်းဆည်း၍ မရပါ။ ${error.message}';
    }
    final message = error.toString();
    if (message.contains('SocketException') ||
        message.contains('Connection refused')) {
      return 'အင်တာနက် သို့မဟုတ် Supabase ချိတ်ဆက်မှုကို စစ်ဆေးပါ။';
    }
    return message
        .replaceFirst('Bad state: ', '')
        .replaceFirst('FormatException: ', '');
  }
}
