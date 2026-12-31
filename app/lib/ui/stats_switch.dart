import 'package:material_ui/material_ui.dart';

import 'rozaneh.dart';

/// The switch of the anonymous daily report (UsageReport), with all that it
/// sends in words.
class StatsSwitch extends StatelessWidget {
  const StatsSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    value: value,
    onChanged: onChanged,
    title: Text(faOr(context, 'آمار ناشناس', 'Anonymous numbers')),
    subtitle: Text(
      faOr(
        context,
        'روزی یکی دو بار نسخهٔ اپ، وصل شدن یا نشدن و حجم مصرف با یه شمارهٔ '
            'تصادفی به روزنه فرستاده میشه. ایمیل، آی‌پی و سایت‌هایی که باز '
            'می‌کنی ذخیره نمیشن.',
        'Once or twice a day the app sends Rozaneh its version, whether it '
            'connected, and the data used, under a random number. Your '
            'email, IP address, and the sites you open are not kept.',
      ),
    ),
  );
}
