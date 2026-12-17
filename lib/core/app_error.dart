import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AppErrorMessage {
  // Only known messages are safe to show. Raw exceptions can contain URLs,
  // SQL details, or text in the wrong language.
  static const _messages = <String, String>{
    'Invalid login credentials': 'အီးမေးလ် သို့မဟုတ် စကားဝှက် မှားနေပါသည်။',
    'Email not confirmed': 'အီးမေးလ်ကို အရင်အတည်ပြုပါ။',
    'User already registered': 'ဤအီးမေးလ်ဖြင့် အကောင့်ဖွင့်ပြီးပါပြီ။',
    'Please sign in': 'အကောင့်ပြန်ဝင်ပါ။',
    'Not authorized': 'ဤလုပ်ဆောင်ချက်အတွက် ခွင့်ပြုချက်မရှိပါ။',
    'Cart is empty': 'ပစ္စည်းမထည့်ရသေးပါ။',
    'Select a product': 'ပစ္စည်းတစ်ခု ရွေးချယ်ပါ',
    'Select a customer': 'ဖောက်သည်တစ်ဦး ရွေးချယ်ပါ',
    'Quantity must be positive': 'အရေအတွက်သည် 0 ထက် ကြီးရမည်',
    'Enter a product name': 'ပစ္စည်းအမည် ထည့်ပါ',
    'This product already exists. Select it to add stock.': 'ဤပစ္စည်း ရှိပြီးသားဖြစ်ပါသည်။ ရှိပြီးသားပစ္စည်းကို ရွေးပြီး လက်ကျန်ထည့်ပါ။',
    'Cannot delete a customer with outstanding debt':
        'အကြွေးကျန်ရှိသော ဖောက်သည်ကို ဖျက်၍မရပါ',
    'Invalid payment': 'ငွေပေးချေမှုအချက်အလက် မှားနေပါသည်။',
    'Invalid purchase item': 'ဝယ်ယူမည့်ပစ္စည်းကို ပြန်စစ်ပါ။',
    'Invalid purchase': 'အဝယ်စာရင်းကို ပြန်စစ်ပါ။',
    'Invalid return quantity': 'ပြန်အပ်မည့် အရေအတွက်ကို ပြန်စစ်ပါ။',
    'Return exceeds unpaid debt':
        'ပြန်အပ်သည့်တန်ဖိုးသည် အကြွေးလက်ကျန်ထက် များနေပါသည်။',
    'A payment is already awaiting review':
        'စစ်ဆေးရန် စောင့်နေသော ငွေလွှဲမှတ်တမ်း ရှိပြီးသားဖြစ်ပါသည်။',
    'Invalid request ID': 'တောင်းဆိုမှုအမှတ် မမှန်ပါ။',
    'Review note is too long': 'စစ်ဆေးချက်မှတ်ချက် ရှည်လွန်းပါသည်။',
    'Only the shop owner can subscribe': 'ဆိုင်ပိုင်ရှင်သာ အသင်းဝင်နိုင်ပါသည်။',
    'Payment method is unavailable': 'ဤငွေပေးချေနည်းကို လတ်တလော မသုံးနိုင်ပါ။',
    'Payment not found': 'ငွေပေးချေမှုမှတ်တမ်း မတွေ့ပါ။',
    'Plan is unavailable. Refresh and try again':
        'ဤအစီအစဉ် မရနိုင်တော့ပါ။ ပြန်လည်ရယူပြီး ထပ်ကြိုးစားပါ။',
    'Upload a payment slip first': 'ငွေလွှဲပြေစာကို အရင်တင်ပါ။',
    'Enter a rejection reason': 'ပယ်ချရသည့် အကြောင်းရင်းကို ဖြည့်ပါ။',
    'Reviewer access required': 'ငွေလွှဲစစ်ဆေးခွင့် လိုအပ်ပါသည်။',
    'Choose a review decision': 'အတည်ပြုမည် သို့မဟုတ် ပယ်ချမည်ကို ရွေးပါ။',
    'Payment details changed. Contact support before sending another payment':
        'ငွေလွှဲအချက်အလက် ပြောင်းသွားပါသည်။ ထပ်မလွှဲမီ အကူအညီတောင်းပါ။',
    'Enter a payment date within the last 90 days':
        'လွန်ခဲ့သော ရက် ၉၀ အတွင်း ငွေလွှဲခဲ့သည့်ရက်ကို ဖြည့်ပါ။',
    'Enter a valid transfer reference': 'မှန်ကန်သော ငွေလွှဲနံပါတ်ကို ဖြည့်ပါ။',
    'Invalid slip path': 'ပြေစာဖိုင်တည်နေရာ မမှန်ပါ။',
    'This payment was already reviewed': 'ဤငွေလွှဲမှတ်တမ်းကို စစ်ဆေးပြီးပါပြီ။',
    'Choose a JPG or PNG image': 'JPG သို့မဟုတ် PNG ပုံကို ရွေးပါ။',
    'Image size cannot exceed 5 MB': 'ပုံအရွယ်အစား 5 MB ထက် မကျော်ရပါ။',
  };

  static String from(
    Object error, {
    required bool english,
    bool billing = false,
  }) {
    String label(String my, String en) => english ? en : my;
    final raw = switch (error) {
      FormatException e => e.message,
      StateError e => e.message,
      AuthException e => e.message,
      PostgrestException e => e.message,
      _ => error.toString(),
    };
    final message = raw.trim().toLowerCase();
    final code = error is PostgrestException
        ? error.code
        : error is AuthException
        ? error.code
        : null;
    for (final entry in _messages.entries) {
      if (message == entry.key.toLowerCase() || raw == entry.value) {
        return label(entry.value, entry.key);
      }
    }
    if (error is AuthRetryableFetchException ||
        RegExp(
          'socketexception|connection refused|timeout|timed out|failed host lookup|clientexception|network is unreachable',
        ).hasMatch(message)) {
      return label(
        'အင်တာနက်ချိတ်ဆက်မှုကို စစ်ပြီး ပြန်ကြိုးစားပါ။',
        'Check your internet connection and try again.',
      );
    }
    if (message.contains('insufficient stock') ||
        raw == 'လက်ကျန်ပမာဏ မလုံလောက်ပါ') {
      return label('ပစ္စည်းလက်ကျန် မလုံလောက်ပါ။', 'Insufficient stock.');
    }
    if (message.contains('sku') &&
        (code == '23505' || error is FormatException)) {
      return label(
        'ဤပစ္စည်းကုဒ်ကို အသုံးပြုပြီးသား ဖြစ်ပါသည်။',
        'This SKU is already in use.',
      );
    }
    if (message == 'customer required' || raw == 'ဖောက်သည်ရွေးချယ်ပါ') {
      return label('ဖောက်သည်ရွေးချယ်ပါ', 'Select a customer');
    }
    if (code == '23505' && billing) {
      return label(
        'ဤငွေလွှဲနံပါတ်ကို တင်ပြီးပါပြီ။ မှတ်တမ်းကို စစ်ဆေးပါ။',
        'This transfer reference was already submitted. Check payment history.',
      );
    }
    if (code == '23505') {
      return label(
        'ဤမှတ်တမ်း ရှိပြီးသားဖြစ်ပါသည်။',
        'This record already exists.',
      );
    }
    if (code == '42501') {
      return label('လုပ်ဆောင်ခွင့် မရှိပါ။', 'Permission denied.');
    }
    if (code == 'PGRST202') {
      return label(
        'ဝန်ဆောင်မှု မပြည့်စုံသေးပါ။ စီမံသူကို ဆက်သွယ်ပါ။',
        'Service setup is incomplete. Contact the administrator.',
      );
    }
    if (message == 'not signed in' ||
        message.contains('refresh token') ||
        code == 'PGRST301') {
      return label('အကောင့်ပြန်ဝင်ပါ။', 'Please sign in again.');
    }
    if (error is AuthException) {
      if (message.contains('rate limit') || error.statusCode == '429') {
        return label(
          'ခဏစောင့်ပြီး ပြန်ကြိုးစားပါ။',
          'Please wait before trying again.',
        );
      }
      if (message.contains('password') || code == 'weak_password') {
        return label(
          'ပိုမိုခိုင်မာသော စကားဝှက်ကို ထည့်ပါ။',
          'Enter a stronger password.',
        );
      }
      if (message.contains('email')) {
        return label(
          'အီးမေးလ်လိပ်စာကို ပြန်စစ်ပါ။',
          'Check your email address.',
        );
      }
      return label(
        'အကောင့်အချက်အလက်ကို စစ်ပြီး ပြန်ကြိုးစားပါ။',
        'Check your account details and try again.',
      );
    }
    if (error is PlatformException) {
      return label(
        'ပုံရွေး၍မရပါ။ အသုံးပြုခွင့်ကို စစ်ပြီး ပြန်ကြိုးစားပါ။',
        'Could not select an image. Check permissions and try again.',
      );
    }
    return label(
      'မအောင်မြင်ပါ။ ထပ်မံကြိုးစားပါ။',
      'Something went wrong. Please try again.',
    );
  }
}
