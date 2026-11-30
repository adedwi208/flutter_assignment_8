import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class TopicSubscribeCard extends StatefulWidget {
  const TopicSubscribeCard({Key? key}) : super(key: key);

  @override
  State<TopicSubscribeCard> createState() => _TopicSubscribeCardState();
}

class _TopicSubscribeCardState extends State<TopicSubscribeCard> {
  static const String _topic = 'kelas';

  bool _subscribed = false;
  bool _loading = false;
  final List<String> _log = [];
  StreamSubscription<RemoteMessage>? _msgSub;

  @override
  void initState() {
    super.initState();
    // Mencatat setiap pesan yang masuk saat app terbuka (foreground),
    // jadi bisa dipakai sebagai bukti pesan topic diterima / tidak.
    _msgSub = FirebaseMessaging.onMessage.listen((RemoteMessage m) {
      final title = m.notification?.title ?? m.data.toString();
      _addLog('DITERIMA: $title (dari ${m.from})');
    });
  }

  @override
  void dispose() {
    _msgSub?.cancel();
    super.dispose();
  }

  String _now() => DateTime.now().toString().substring(11, 19);

  void _addLog(String text) {
    if (!mounted) return;
    setState(() => _log.insert(0, '[${_now()}] $text'));
  }

  Future<void> _toggle() async {
    setState(() => _loading = true);
    try {
      if (_subscribed) {
        await FirebaseMessaging.instance.unsubscribeFromTopic(_topic);
        _subscribed = false;
        _addLog('UNSUBSCRIBE dari topic "$_topic" berhasil');
      } else {
        await FirebaseMessaging.instance.subscribeToTopic(_topic);
        _subscribed = true;
        _addLog('SUBSCRIBE ke topic "$_topic" berhasil');
      }
    } catch (e) {
      _addLog('GAGAL: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  _subscribed
                      ? Icons.notifications_active
                      : Icons.notifications_off,
                  color: _subscribed ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Topic "$_topic": ${_subscribed ? "Subscribed" : "Belum subscribe"}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loading ? null : _toggle,
              icon: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(_subscribed ? Icons.unsubscribe : Icons.add_alert),
              label: Text(_subscribed ? 'Unsubscribe' : 'Subscribe'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _subscribed ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
            if (_log.isNotEmpty) ...[
              const Divider(height: 24),
              const Text('Log:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              ..._log
                  .take(8)
                  .map((l) => Text(l, style: const TextStyle(fontSize: 12))),
            ],
          ],
        ),
      ),
    );
  }
}
