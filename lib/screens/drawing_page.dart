
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/providers/drawing_provider.dart';
import 'package:myapp/widgets/drawing_canvas.dart';
import 'dart:io';
import 'dart:developer' as developer;

class DrawingPage extends StatefulWidget {
  final String sessionId;

  const DrawingPage({super.key, required this.sessionId});

  @override
  State<DrawingPage> createState() => _DrawingPageState();
}

class _DrawingPageState extends State<DrawingPage> {
  static const platform = MethodChannel('com.example.myapp/wallpaper');

  @override
  void initState() {
    super.initState();
    _saveSessionId();
  }

  Future<void> _saveSessionId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_session_id', widget.sessionId);
    developer.log('Session ID ${widget.sessionId} saved to SharedPreferences', name: 'DrawingPage');
  }

  Future<void> _leaveSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_session_id');
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _activateLiveWallpaper() async {
    try {
      await platform.invokeMethod('activate');
    } on PlatformException catch (e) {
      developer.log("Failed to activate wallpaper: '${e.message}'.", name: 'DrawingPage', error: e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DrawingProvider(sessionId: widget.sessionId),
      child: Consumer<DrawingProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Session: ${widget.sessionId}'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.exit_to_app),
                  onPressed: _leaveSession,
                  tooltip: 'Quitter la session',
                ),
                if (Platform.isAndroid)
                  IconButton(
                    icon: const Icon(Icons.wallpaper),
                    onPressed: _activateLiveWallpaper,
                    tooltip: 'Activer le fond d\'écran',
                  ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () => _showShareDialog(context, widget.sessionId),
                  tooltip: 'Partager la session',
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => provider.clearCanvas(),
                  tooltip: 'Effacer le canevas',
                ),
              ],
            ),
            body: const DrawingCanvas(),
            bottomNavigationBar: const DrawingToolbar(),
          );
        },
      ),
    );
  }

  void _showShareDialog(BuildContext context, String sessionId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Partager la session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Donnez cet ID à vos amis pour qu'ils rejoignent la session :"),
              const SizedBox(height: 16),
              SelectableText(
                sessionId,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: sessionId));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('ID de session copié !')),
                );
              },
              child: const Text('Copier l\'ID'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }
}

class DrawingToolbar extends StatelessWidget {
  const DrawingToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Consumer<DrawingProvider>(
        builder: (context, provider, child) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const ColorPicker(),
              Expanded(
                child: Slider(
                  value: provider.selectedStrokeWidth,
                  min: 1.0,
                  max: 20.0,
                  onChanged: (value) {
                    provider.changeStrokeWidth(value);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class ColorPicker extends StatelessWidget {
  const ColorPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<DrawingProvider>(context);
    const List<Color> colors = [
      Colors.black,
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.amber,
      Colors.purple,
    ];

    return Row(
      children: colors.map((color) {
        bool isSelected = provider.selectedColor == color;
        return GestureDetector(
          onTap: () => provider.changeColor(color),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4.0),
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? Colors.white : Colors.black26,
                width: 2.0,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(178), // 0.7 opacity
                        blurRadius: 6.0,
                        spreadRadius: 2.0,
                      )
                    ]
                  : [],
            ),
          ),
        );
      }).toList(),
    );
  }
}
