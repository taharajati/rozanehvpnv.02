import 'package:material_ui/material_ui.dart';

import 'rozaneh.dart';
import 'widgets.dart';

/// Where the person is on Mozilla's sign-in pages, which have no Persian:
/// the guide above the page explains the one on screen.
enum SignInPageStep {
  email(1),
  newPassword(2),
  password(2),
  code(3),
  appCode(3),
  done(3);

  const SignInPageStep(this.number);

  /// Which of the three steps shown in the guide this is.
  final int number;

  /// The step of the page at [path] on accounts.firefox.com, or null for a
  /// page this app does not know: the guide then stays as it was.
  static SignInPageStep? ofPath(String path) =>
      switch (path.replaceAll(RegExp(r'^/+|/+$'), '')) {
        '' => email,
        'signup' ||
        'inline_passwordless_sync_setup' ||
        'post_verify/third_party_auth/set_password' => newPassword,
        'signin' || 'signin_passkey_fallback' => password,
        'confirm_signup_code' ||
        'signin_token_code' ||
        'signin_passwordless_code' ||
        'signin_unblock' => code,
        'signin_totp_code' => appCode,
        'signup_confirmed' ||
        'signin_confirmed' ||
        'connect_another_device' ||
        'pair' => done,
        _ => null,
      };

  String title(BuildContext context) => switch (this) {
    email => faOr(context, 'ایمیلت رو بنویس', 'Type your email'),
    newPassword => faOr(context, 'یه رمز تازه بساز', 'Make a new password'),
    password => faOr(context, 'رمز اکانتت رو بزن', 'Type your password'),
    code => faOr(context, 'کد ایمیل رو وارد کن', 'Type the code'),
    appCode => faOr(context, 'کد دومرحله‌ای رو بزن', 'Type the app code'),
    done => faOr(context, 'تموم شد', 'All done'),
  };

  String hint(BuildContext context) => switch (this) {
    email => faOr(
      context,
      'بعد دکمهٔ بنفش رو بزن. اگه اکانت نداری، همین‌جا رایگان ساخته میشه.',
      'Then press the purple button. No account? This makes a free one.',
    ),
    newPassword => faOr(
      context,
      'حداقل ۸ حرف و عدد، توی هر دو خونه یکی. رمز خود ایمیلت رو نزن.',
      'At least 8 characters, the same in both boxes. Not your email\'s own.',
    ),
    password => faOr(
      context,
      'این ایمیل از قبل اکانت موزیلا داره. یادت نیست؟ '
          'پایین صفحه Forgot password رو بزن.',
      'This email already has a Mozilla account. Forgotten it? '
          'Press Forgot password.',
    ),
    code => faOr(
      context,
      'برو ایمیلت رو ببین و برگرد؛ این صفحه رو نبند. '
          'نیومده؟ پوشهٔ Spam رو هم ببین.',
      'Look in your email and come back; keep this page open. '
          'Nothing there? Look in Spam too.',
    ),
    appCode => faOr(
      context,
      'کد رو از برنامهٔ تأیید دومرحله‌ای خودت بردار.',
      'It is in your own authenticator app.',
    ),
    done => faOr(
      context,
      'چند ثانیه صبر کن، خودش وصل میشه.',
      'Wait a few seconds; it goes on by itself.',
    ),
  };
}

/// Above Mozilla's page: the step on screen, in the app's language.
class SignInGuideBar extends StatelessWidget {
  const SignInGuideBar({super.key, required this.step});

  final SignInPageStep step;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ColoredBox(
      color: rozanehInk,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            _Number(step == SignInPageStep.done ? null : step.number),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.title(context),
                      style: text.titleSmall?.copyWith(
                        color: rozanehSun,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.hint(context),
                      style: text.bodySmall?.copyWith(color: Colors.white),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (var i = 1; i <= 3; i++) ...[
                          if (i > 1) const SizedBox(width: 4),
                          Expanded(
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                color: i <= step.number
                                    ? rozanehSun
                                    : Colors.white24,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A step's number in the sun's color; a tick without one.
class _Number extends StatelessWidget {
  const _Number(this.number);

  final int? number;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 16,
    backgroundColor: rozanehSun,
    foregroundColor: rozanehInk,
    child: number == null
        ? const Icon(Icons.check_rounded, size: 20)
        : Text(
            faOr(context, '۰۱۲۳۴۵۶۷۸۹'[number!], '$number'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
  );
}

Future<void> openRozanehGuide(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(builder: (_) => const RozanehGuidePage()),
    );

/// How to connect for the first time, and what to do when it does not work.
class RozanehGuidePage extends StatelessWidget {
  const RozanehGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    String t(String fa, String en) => faOr(context, fa, en);
    final steps = [
      (
        t('«شروع رایگان و اتصال» رو بزن', 'Press "Start free and connect"'),
        t(
          'صفحهٔ موزیلا (سازندهٔ فایرفاکس) داخل خود اپ باز میشه.',
          'The page of Mozilla, who make Firefox, opens inside the app.',
        ),
      ),
      (
        t('ایمیلت رو بنویس', 'Type your email'),
        t(
          'بعد دکمهٔ بنفش Sign up or sign in رو بزن. لازم نیست از قبل اکانت '
              'داشته باشی. گزینه‌های Google و Apple رو هم لازم نداری.',
          'Then press the purple "Sign up or sign in". You need no account '
              'beforehand, nor the Google and Apple buttons.',
        ),
      ),
      (
        t('یه رمز تازه بساز', 'Make a new password'),
        t(
          'حداقل ۸ حرف و عدد، توی هر دو خونه عین هم، بعد Create account. '
              'رمز خود ایمیلت رو نزن.',
          'At least 8 characters, the same in both boxes, then "Create '
              'account". Do not use your email\'s own password.',
        ),
      ),
      (
        t('کد رو از ایمیلت بیار', 'Get the code from your email'),
        t(
          'موزیلا یه کد برات ایمیل می‌کنه. ببینش، برگرد به روزنه و واردش کن.',
          'Mozilla emails you a code. Look at it, come back, and type it.',
        ),
      ),
      (
        t('وصل شو', 'Connect'),
        t(
          'خودش وصل میشه. اگه گوشی برای VPN اجازه خواست، قبول کن. از دفعهٔ '
              'بعد فقط دکمهٔ وسط صفحه رو می‌زنی.',
          'It connects by itself. If the phone asks to allow a VPN, accept. '
              'From then on it is only the button in the middle.',
        ),
      ),
    ];
    final problems = [
      (
        t('کد به ایمیلم نیومد', 'The code did not arrive'),
        t(
          'یکی دو دقیقه صبر کن و پوشهٔ Spam رو ببین. اگه نبود، توی همون صفحه '
              'ارسال دوباره رو بزن و درست بودن ایمیل رو هم چک کن.',
          'Wait a minute or two and look in Spam. If it is not there, ask for '
              'a new code on that page, and check the email address.',
        ),
      ),
      (
        t('صفحهٔ ورود باز نمیشه', 'The sign-in page does not open'),
        t(
          'برگرد و دوباره امتحان کن. اگه نشد، از وای‌فای برو روی اینترنت '
              'گوشی یا برعکس.',
          'Go back and try again. If that fails, change between Wi-Fi and '
              'mobile data.',
        ),
      ),
      (
        t('میگه رمز اشتباهه', 'It says the password is wrong'),
        t(
          'یعنی با این ایمیل قبلاً اکانت موزیلا ساختی. Forgot password رو '
              'بزن و رمز تازه بذار.',
          'This email already has a Mozilla account. Press "Forgot password" '
              'and set a new one.',
        ),
      ),
      (
        t('وارد شدم ولی وصل نمیشه', 'Signed in, but it does not connect'),
        t(
          'توی صفحهٔ اصلی «امتحان یه راه دیگه» رو بزن. چند بار هم بشه زد.',
          'Press "Try another way" on the home page, more than once if needed.',
        ),
      ),
      (
        t('رمزم به شما می‌رسه؟', 'Do you get my password?'),
        t(
          'نه. رمز رو توی صفحهٔ خود موزیلا می‌نویسی و برای ما فرستاده نمیشه.',
          'No. You type it on Mozilla\'s own page; it is not sent to us.',
        ),
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(t('آموزش روزنه', 'How to use Rozaneh'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                t(
                  'فقط بار اول این پنج قدم رو می‌ری و کلاً رایگانه.',
                  'Five steps, only the first time, and free.',
                ),
                style: text.bodyMedium,
              ),
              const SizedBox(height: 16),
              for (final (i, (title, body)) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Number(i + 1),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: text.titleMedium),
                            const SizedBox(height: 4),
                            Text(body, style: text.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                t('اگه گیر کردی', 'If you are stuck'),
                style: text.titleLarge,
              ),
              const SizedBox(height: 8),
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, (title, body)) in problems.indexed) ...[
                      if (i > 0) const Divider(height: 24),
                      Text(title, style: text.titleSmall),
                      const SizedBox(height: 4),
                      Text(body, style: text.bodyMedium),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
