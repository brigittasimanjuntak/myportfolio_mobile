import 'package:flutter/material.dart';
import 'package:myportfolio_mobile/widgets/left_drawer.dart';
import 'package:myportfolio_mobile/models/artwork.dart';
import 'package:myportfolio_mobile/services/api_client.dart';
import 'package:myportfolio_mobile/services/auth_state.dart';
import 'package:myportfolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ArtworkFormPage extends StatefulWidget {
  const ArtworkFormPage({super.key});

  @override
  State<ArtworkFormPage> createState() => _ArtworkFormPageState();
}

class _ArtworkFormPageState extends State<ArtworkFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _title = "";
  String _artist = "";
  String _medium = "digital-art";
  String _imageUrl = "";
  String _description = "";

  final List<String> _mediums = [
    'digital-art',
    'traditional',
    'sketch',
    '3d-model',
    'photography',
    'other',
  ];

  // UI II A
  Widget _buildTextInput({
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
    int maxLines = 1,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextFormField(
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        ),
        onChanged: onChanged,
        validator: (String? value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return "$label tidak boleh kosong!";
          }
          return null;
        },
      ),
    );
  }

  void _showSummaryDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Artwork berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                Text('Title: $_title'),
                const SizedBox(height: 4),
                Text('Artist: $_artist'),
                const SizedBox(height: 4),
                Text('Medium: $_medium'),
                const SizedBox(height: 4),
                Text('URL: $_imageUrl'),
                const SizedBox(height: 4),
                Text('Description: $_description'),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.pop(context);
                _formKey.currentState!.reset();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add New Artwork',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1C1917),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextInput(
                label: "Title",
                hint: "Artwork Title",
                onChanged: (val) => setState(() => _title = val),
              ),
              _buildTextInput(
                label: "Artist",
                hint: "Artist Name",
                onChanged: (val) => setState(() => _artist = val),
              ),

              // Dropdown Medium
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Art Medium",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  initialValue: _medium,
                  items: _mediums
                      .map(
                        (medium) => DropdownMenuItem(
                          value: medium,
                          child: Text(medium),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => setState(() => _medium = val!),
                ),
              ),

              _buildTextInput(
                label: "URL",
                hint: "https://i.imgur.com/...",
                onChanged: (val) => setState(() => _imageUrl = val),
                isRequired: true,
              ),
              _buildTextInput(
                label: "Description",
                hint: "Describe your masterpiece...",
                onChanged: (val) => setState(() => _description = val),
                maxLines: 4,
                isRequired: false,
              ),

              // Tombol Simpan
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(
                        const Color(0xFFFF218D),
                      ),
                      foregroundColor: WidgetStateProperty.all(Colors.white),
                      padding: WidgetStateProperty.all(
                        const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 12,
                        ),
                      ),
                    ),
                    onPressed: () async {
                      // 1. Validasi form dulu (jangan kirim kalau ada yang kosong)
                      if (!_formKey.currentState!.validate()) return;

                      // 2. Cek apakah user udah login (lempar ke halaman Login kalau belum)
                      final isLoggedIn = await ensureLoggedIn(context);
                      if (!isLoggedIn) return;

                      // 3. Ambil token dari AuthState
                      final token = context.read<AuthState>().token;
                      if (token == null) return;

                      final newArtwork = Artwork(
                        title: _title,
                        description: _description,
                        artist: _artist,
                        medium: _medium,
                        imageUrl: _imageUrl,
                      );

                      // 5. Tembak API
                      try {
                        await context.read<ApiClient>().createArtwork(
                          newArtwork,
                          token: token,
                        );

                        // SUKSES
                        if (!context.mounted) return;
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Sukses!'),
                            content: Text(
                              'Artwork "${newArtwork.title}" berhasil disimpan!',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx); // Tutup dialog
                                  Navigator.pop(context); // Balik ke halaman sebelumnya (Menu/Gallery)
                                },
                                child: const Text('OK'),
                              ),
                            ],
                          ),
                        );
                      } on ApiException catch (e) {
                        // GAGAL
                        if (!context.mounted) return;
                        if (e.statusCode == 401) {
                          // Paksa Logout!
                          context.read<AuthState>().logout();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Sesi kamu sudah habis. Silakan login ulang.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );

                          // Tendang user balik ke halaman awal
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gagal menyimpan: ${e.message}'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Terjadi kesalahan jaringan: $e'),
                          ),
                        );
                      }
                    },
                    child: const Text("Save", style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
