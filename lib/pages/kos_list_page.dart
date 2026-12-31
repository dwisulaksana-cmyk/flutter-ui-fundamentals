// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/kos_service.dart';
import '../widgets/role_guard.dart';

class KosListPage extends StatefulWidget {
  const KosListPage({super.key, required this.role});

  final String role;

  @override
  State<KosListPage> createState() => _KosListPageState();
}

class _KosListPageState extends State<KosListPage> {
  final _service = KosService();
  List<Kos> _kosList = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _fetchKos();
  }

  Future<void> _fetchKos() async {
    try {
      final kosList = await _service.fetchAll();
      if (!mounted) return;
      setState(() {
        _kosList = kosList;
        _isLoading = false;
        _loadError = null;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.message;
      });
      _showError(error.message);
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
      _showError(error.toString());
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    await _fetchKos();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _showKosDialog({Kos? kos}) async {
    final formValue = await showDialog<Map<String, Object>>(
      context: context,
      builder: (_) => _KosFormDialog(kos: kos),
    );

    if (formValue == null || !mounted) return;

    final name = formValue['name'] as String;
    final address = formValue['address'] as String;
    final price = formValue['price'] as int;

    try {
      if (kos == null) {
        await _service.createKos(name: name, address: address, price: price);
        if (!mounted) return;
        _showSuccess('Kos berhasil ditambahkan');
      } else {
        await _service.updateKos(
          kos.id,
          name: name,
          address: address,
          price: price,
        );
        if (!mounted) return;
        _showSuccess('Kos berhasil diperbarui');
      }
      await _refresh();
    } on PostgrestException catch (error) {
      if (!mounted) return;
      _showError(error.message);
    } on Exception catch (error) {
      if (!mounted) return;
      _showError(error.toString());
    }
  }

  Future<void> _confirmDelete(Kos kos) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kos'),
        content: Text('Yakin ingin menghapus ${kos.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await _service.deleteKos(kos.id);
      if (!mounted) return;
      _showSuccess('Kos berhasil dihapus');
      await _refresh();
    } on PostgrestException catch (error) {
      if (!mounted) return;
      _showError(error.message);
    } on Exception catch (error) {
      if (!mounted) return;
      _showError(error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kos'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: _kosList.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 180),
                        Center(child: Text('Belum ada data kos.')),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: _kosList.length,
                      itemBuilder: (context, index) {
                        final kos = _kosList[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: ListTile(
                            title: Text(kos.name),
                            subtitle: Text('${kos.address}\nRp ${kos.price}'),
                            isThreeLine: true,
                            trailing: Wrap(
                              spacing: 4,
                              children: [
                                IconButton(
                                  tooltip: 'Edit',
                                  onPressed: () => _showKosDialog(kos: kos),
                                  icon: const Icon(Icons.edit),
                                ),
                                IconButton(
                                  tooltip: 'Hapus',
                                  onPressed: () => _confirmDelete(kos),
                                  icon: const Icon(Icons.delete),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
      floatingActionButton: RoleGuard(
        role: widget.role,
        allowed: const ['owner', 'admin'],
        child: FloatingActionButton.extended(
          onPressed: () => _showKosDialog(),
          icon: const Icon(Icons.add_home),
          label: const Text('Tambah Kos'),
        ),
      ),
    );
  }
}

class _KosFormDialog extends StatefulWidget {
  const _KosFormDialog({this.kos});

  final Kos? kos;

  @override
  State<_KosFormDialog> createState() => _KosFormDialogState();
}

class _KosFormDialogState extends State<_KosFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.kos?.name ?? '');
    _addressController = TextEditingController(text: widget.kos?.address ?? '');
    _priceController = TextEditingController(
      text: widget.kos?.price.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.kos != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Kos' : 'Tambah Kos'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Kos'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama kos wajib diisi'
                    : null,
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: 'Alamat'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Alamat wajib diisi'
                    : null,
              ),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga'),
                validator: (value) {
                  final price = int.tryParse(value?.trim() ?? '');
                  if (price == null || price <= 0) {
                    return 'Harga harus berupa angka positif';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop({
              'name': _nameController.text.trim(),
              'address': _addressController.text.trim(),
              'price': int.parse(_priceController.text.trim()),
            });
          },
          child: Text(isEditing ? 'Perbarui' : 'Simpan'),
        ),
      ],
    );
  }
}
