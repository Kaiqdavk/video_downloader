import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_yt_dlp/flutter_yt_dlp.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Baixador',
        theme: ThemeData.dark(),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController();
  final _ytdlp = FlutterYtDlp();
  String _status = 'Cole um link e toque em Baixar';
  double _progress = 0;
  bool _busy = false;

  Future<void> _download() async {
    final url = _controller.text.trim();
    if (url.isEmpty) return;

    setState(() {
      _busy = true;
      _progress = 0;
      _status = 'Preparando...';
    });

    try {
      if (Platform.isAndroid) {
        await Permission.videos.request();
      }

      final dir = await getApplicationDocumentsDirectory();
      final outDir = Directory('${dir.path}/videos');
      if (!await outDir.exists()) await outDir.create(recursive: true);

      final result = await _ytdlp.download(
        url: url,
        outputDir: outDir.path,
        maxHeight: 1080,
        onProgress: (p) {
          if (mounted) {
            setState(() => _progress = p.percentage / 100);
          }
        },
      );

      setState(() {
        _busy = false;
        _progress = 1;
        _status = 'Salvo em: ${result.outputPath}';
      });
    } catch (e) {
      setState(() {
        _busy = false;
        _status = 'Erro: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Baixador de Videos')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'URL do video',
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
              enabled: !_busy,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _busy ? null : _download,
              icon: const Icon(Icons.download),
              label: Text(_busy ? 'Baixando...' : 'Baixar'),
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 12),
            Text(_status, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
