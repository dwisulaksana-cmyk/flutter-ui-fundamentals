// Nama: Made Dwi Sulaksana
// NIM: 2415051047

import 'package:supabase_flutter/supabase_flutter.dart';

class Kos {
  const Kos({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    required this.price,
  });

  final String id;
  final String ownerId;
  final String name;
  final String address;
  final int price;

  factory Kos.fromMap(Map<String, dynamic> map) {
    return Kos(
      id: map['id'].toString(),
      ownerId: map['owner_id'].toString(),
      name: map['name'] as String,
      address: map['address'] as String,
      price: (map['price'] as num).toInt(),
    );
  }
}

class KosService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Kos>> fetchAll() async {
    final rows = await _client
        .from('kos')
        .select()
        .order('created_at', ascending: false);

    return rows.map((row) => Kos.fromMap(row)).toList();
  }

  Future<Kos> createKos({
    required String name,
    required String address,
    required int price,
  }) async {
    final row = await _client
        .from('kos')
        .insert({'name': name, 'address': address, 'price': price})
        .select()
        .single();

    return Kos.fromMap(row);
  }

  Future<Kos> updateKos(
    String id, {
    required String name,
    required String address,
    required int price,
  }) async {
    final rows = await _client
        .from('kos')
        .update({'name': name, 'address': address, 'price': price})
        .eq('id', id)
        .select();

    if (rows.isEmpty) {
      throw Exception('Akses ditolak oleh RLS (bukan pemilik kos)');
    }

    return Kos.fromMap(rows.first);
  }

  Future<Kos> deleteKos(String id) async {
    final rows = await _client.from('kos').delete().eq('id', id).select();

    if (rows.isEmpty) {
      throw Exception('Akses ditolak oleh RLS (bukan pemilik kos)');
    }

    return Kos.fromMap(rows.first);
  }
}
