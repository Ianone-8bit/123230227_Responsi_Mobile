import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/game.dart';
import '../models/game_detail.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';
import '../services/image_helper.dart';
import '../services/library_notifier.dart';

class DetailPage extends StatefulWidget {
  final int gameId;
  final Game? game;
  const DetailPage({super.key, required this.gameId, this.game});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late Future<GameDetail> _detailFuture;
  late bool _inLibrary;

  @override
  void initState() {
    super.initState();
    _detailFuture = ApiService.fetchGameDetail(widget.gameId);
    _inLibrary = HiveService.isInLibrary(widget.gameId);
  }

  Future<void> _addToLibrary(GameDetail detail) async {
    final game = Game(
      id: detail.id,
      title: detail.title,
      thumbnail: detail.thumbnail,
      shortDescription: detail.description.length > 100
          ? detail.description.substring(0, 100)
          : detail.description,
      genre: detail.genre,
      platform: detail.platform,
      publisher: detail.publisher,
      developer: detail.developer,
      releaseDate: detail.releaseDate,
    );
    await HiveService.addGame(game);
    setState(() => _inLibrary = true);
    notifyLibraryChanged(); // <-- trigger Library & Profile refresh
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${detail.title} ditambahkan ke Library!'),
          backgroundColor: Colors.green[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: FutureBuilder<GameDetail>(
        future: _detailFuture,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
                child: Text('Error: ${snap.error}',
                    style: const TextStyle(color: Colors.grey)));
          }
          final d = snap.data!;
          return _DetailBody(
            detail: d,
            inLibrary: _inLibrary,
            onAdd: () => _addToLibrary(d),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final GameDetail detail;
  final bool inLibrary;
  final VoidCallback onAdd;

  const _DetailBody({required this.detail, required this.inLibrary, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CachedNetworkImage(
            imageUrl: ImageHelper.proxyUrl(detail.thumbnail),
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(
              height: 220, color: const Color(0xFF2C2C2C),
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (_, __, ___) => Container(
              height: 220, color: const Color(0xFF2C2C2C),
              child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  _Badge(label: detail.genre, color: const Color(0xFF00BFFF)),
                  const SizedBox(width: 8),
                  _Badge(label: detail.platform, color: Colors.orange),
                ]),
                const SizedBox(height: 10),
                Text(detail.title,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 10),
                Row(children: [
                  _InfoColumn(label: 'Release Date', value: detail.releaseDate),
                  const SizedBox(width: 24),
                  _InfoColumn(label: 'Publisher', value: detail.publisher),
                  const SizedBox(width: 24),
                  _InfoColumn(label: 'Developer', value: detail.developer),
                ]),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: inLibrary ? null : onAdd,
                    icon: Icon(inLibrary ? Icons.check : Icons.add),
                    label: Text(inLibrary ? '✓ In Library' : '+ Get'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: inLibrary ? const Color(0xFF2C2C2C) : const Color(0xFF00BFFF),
                      foregroundColor: inLibrary ? Colors.grey : Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: inLibrary ? const BorderSide(color: Colors.grey) : BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (detail.screenshots.isNotEmpty) ...[
                  const Text('Screenshots',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 130,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: detail.screenshots.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) => ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: CachedNetworkImage(
                          imageUrl: ImageHelper.proxyUrl(detail.screenshots[i].image),
                          width: 210, height: 130, fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 210, color: const Color(0xFF2C2C2C),
                            child: const Icon(Icons.image, color: Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                const Text('Overview',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                Text(detail.description,
                    style: TextStyle(color: Colors.grey[300], fontSize: 14, height: 1.5)),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoColumn extends StatelessWidget {
  final String label;
  final String value;
  const _InfoColumn({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 11)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}