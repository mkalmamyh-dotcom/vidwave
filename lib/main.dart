import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'water.dart';

// [أعلى الخلفية، أسفلها، لون الماء]
const themes = <String, List<Color>>{
  'المحيط': [Color(0xFF021B3A), Color(0xFF065A82), Color(0xFF38D6E8)],
  'الغروب': [Color(0xFF2D1152), Color(0xFFB2456E), Color(0xFFFFB56B)],
  'الغابة': [Color(0xFF06231D), Color(0xFF14665A), Color(0xFF8EE6A8)],
  'الليل': [Color(0xFF000000), Color(0xFF171A3A), Color(0xFF7C6BFF)],
};

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
        home: const Directionality(textDirection: TextDirection.rtl, child: Home()),
      );
}

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const channel = MethodChannel('share');
  final link = TextEditingController();
  final server = TextEditingController(text: 'http://192.168.1.10:8000');
  final dio = Dio();
  String theme = 'المحيط', quality = '720', status = '';
  String? title;
  double? progress;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    load();
    channel.setMethodCallHandler((call) async => receive(call.arguments as String?));
    channel.invokeMethod<String>('initial').then(receive);
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      theme = p.getString('theme') ?? theme;
      server.text = p.getString('server') ?? server.text;
    });
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('theme', theme);
    await p.setString('server', server.text.trim());
  }

  void receive(String? text) {
    final url = RegExp(r'https?://\S+').firstMatch(text ?? '')?.group(0);
    if (url == null || !mounted) return;
    setState(() {
      link.text = url;
      title = null;
      status = 'وصل الرابط، اختر الجودة واضغط تحميل';
    });
  }

  Future<void> download() async {
    final url = link.text.trim();
    if (!url.startsWith('http')) {
      setState(() => status = 'الصق رابطاً يبدأ بـ http');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      progress = null;
      title = null;
      status = 'السيرفر يجهّز الفيديو...';
    });
    File? file;
    try {
      await save();
      final base = server.text.trim();
      final info = await dio.get('$base/info', queryParameters: {'url': url});
      setState(() => title = info.data['title']);
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/vid_${DateTime.now().millisecondsSinceEpoch}.mp4');
      await dio.download('$base/download', file.path,
          queryParameters: {'url': url, 'q': quality},
          onReceiveProgress: (got, total) {
        if (total > 0 && mounted) {
          setState(() {
            progress = got / total;
            status = 'جارٍ التحميل ${(got * 100 / total).round()}%';
          });
        }
      });
      await Gal.putVideo(file.path);
      status = 'تم الحفظ في معرض الصور ✅';
    } on DioException {
      status = 'تعذّر التحميل. تأكد أن السيرفر يعمل وأن الرابط عام';
    } catch (e) {
      status = 'تعذّر الحفظ: $e';
    } finally {
      if (file != null && await file.exists()) await file.delete();
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration field(String hint, IconData icon) => InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.white12,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none));

  @override
  Widget build(BuildContext context) {
    final colors = themes[theme] ?? themes.values.first;
    return Scaffold(
      body: Water(
        colors: colors,
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.all(24), children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Icon(Icons.water_drop, size: 90, color: colors[2]),
            ),
            const Text('VidWave',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900)),
            const SizedBox(height: 24),
            TextField(
              controller: link,
              textDirection: TextDirection.ltr,
              decoration: field('الصق رابط الفيديو', Icons.link).copyWith(
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.paste),
                      onPressed: () async =>
                          receive((await Clipboard.getData('text/plain'))?.text))),
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: [
                for (final q in ['360', '720', '1080'])
                  ButtonSegment(value: q, label: Text('${q}p'))
              ],
              selected: {quality},
              onSelectionChanged: (v) => setState(() => quality = v.first),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: colors[2],
                  foregroundColor: colors[0],
                  padding: const EdgeInsets.all(18)),
              onPressed: busy ? null : download,
              icon: const Icon(Icons.download),
              label: const Text('تحميل الفيديو'),
            ),
            const SizedBox(height: 16),
            if (busy) LinearProgressIndicator(value: progress, color: colors[2]),
            if (title != null) Text(title!, textAlign: TextAlign.center),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Text(status, key: ValueKey(status), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 24),
            Wrap(alignment: WrapAlignment.center, spacing: 10, children: [
              for (final t in themes.entries)
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: t.value[2]),
                  showCheckmark: false,
                  label: Text(t.key),
                  selected: theme == t.key,
                  onSelected: (_) {
                    setState(() => theme = t.key);
                    save();
                  },
                )
            ]),
            const SizedBox(height: 24),
            TextField(
              controller: server,
              textDirection: TextDirection.ltr,
              decoration: field('عنوان السيرفر', Icons.dns),
            ),
          ]),
        ),
      ),
    );
  }
}
