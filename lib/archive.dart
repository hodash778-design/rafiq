import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:url_launcher/url_launcher.dart';
import 'more.dart';
import 'plus.dart';
import 'pro.dart';

/// تلاوات من أرشيف الإنترنت لقراء غير موجودين في mp3quran (ليست مصاحف مضمونة الاكتمال)
const archiveReciters = {'عبد الرحمن مسعد': 'a2025112aaaaa5', 'سلمان عبيد المطيري': 'salman-obaid-al-mutairi'};

class ArchiveReciter extends StatelessWidget {
  final String name;
  const ArchiveReciter(this.name, {super.key});

  Future<List<(String, Uri)>> load() async {
    final id = archiveReciters[name]!;
    final c = HttpClient();
    try {
      final r = await (await c.getUrl(Uri.parse('https://archive.org/metadata/$id'))).close();
      final files = jsonDecode(await r.transform(utf8.decoder).join())['files'] as List;
      final quran = await asset('quran') as List;
      final out = <(String, Uri)>[];
      for (final f in files) {
        final n = '${f['name']}';
        if (!n.endsWith('.mp3')) continue;
        var title = n.substring(0, n.length - 4);
        final number = int.tryParse(title);
        if (number != null && number >= 1 && number <= 114) title = 'سورة ${quran[number - 1]['name']}';
        out.add((title, Uri(scheme: 'https', host: 'archive.org', pathSegments: ['download', id, ...n.split('/')])));
      }
      if (out.isEmpty) throw Exception('empty');
      return out;
    } finally {
      c.close();
    }
  }

  @override
  Widget build(BuildContext context) => page(
      name,
      FutureBuilder(
          future: load(),
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(tl('تعذر تحميل التلاوات')));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            final l = s.data!;
            return ListView.builder(
                itemCount: l.length,
                itemBuilder: (_, i) => ListTile(
                    title: Text(l[i].$1),
                    trailing: IconButton(icon: const Icon(Icons.download), onPressed: () => launchUrl(l[i].$2, mode: LaunchMode.externalApplication)),
                    onTap: () async {
                      await quranPlayer.setAudioSource(ConcatenatingAudioSource(children: [for (final e in l) AudioSource.uri(e.$2, tag: MediaItem(id: '${e.$2}', title: e.$1, artist: name))]), initialIndex: i);
                      quranPlayer.play();
                    }));
          }));
}
