import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/game.dart';
import '../services/hive_service.dart';
import '../services/image_helper.dart';
import '../services/library_notifier.dart';
import 'detail_page.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<Game> _games = [];

  @override
  void initState() {
    super.initState();
    _load();
    // Listen ke notifier, reload setiap ada perubahan library
    libraryNotifier.addListener(_load);
  }

  @override
  void dispose() {
    libraryNotifier.removeListener(_load);
    super.dispose();
  }

  void _load() {
    if (mounted) setState(() => _games = HiveService.getLibrary());
  }

  Future<void> _delete(int id) async {
    await HiveService.removeGame(id);
    notifyLibraryChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Anda', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: _games.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.library_add_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Library kosong.\nTambahkan game dari halaman Browse.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _games.length,
              itemBuilder: (context, i) {
                final g = _games[i];
                return InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => DetailPage(gameId: g.id, game: g)),
                  ),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                          child: CachedNetworkImage(
                            imageUrl: ImageHelper.proxyUrl(g.thumbnail),
                            width: 110, height: 75, fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              width: 110, height: 75,
                              color: const Color(0xFF2C2C2C),
                              child: const Icon(Icons.image, color: Colors.grey),
                            ),
                            errorWidget: (_, __, ___) => Container(
                              width: 110, height: 75,
                              color: const Color(0xFF2C2C2C),
                              child: const Icon(Icons.broken_image, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14),
                                  maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00BFFF).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(g.genre,
                                    style: const TextStyle(
                                        color: Color(0xFF00BFFF), fontSize: 11, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(height: 4),
                              Text(g.platform,
                                  style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _delete(g.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}