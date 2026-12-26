import 'dart:io';

const String namaFile = 'data_warung.txt';

class Barang {
  String nama;
  int jumlah;
  int harga;

  Barang(this.nama, this.jumlah, this.harga);

  String toTxt() => '$nama|$jumlah|$harga';

  factory Barang.fromTxt(String baris) {
    final bagian = baris.split('|');
    return Barang(
      bagian[0],
      int.tryParse(bagian[1]) ?? 0,
      int.tryParse(bagian[2]) ?? 0,
    );
  }
}

void main() {
  List<Barang> daftar = bacaData();

  while (true) {
    print('\n=== MENU CRUD WARUNG');
    print('1. Tambah Barang (Create)');
    print('2. Tampilkan Barang (Read)');
    print('3. Ubah Barang (Update)');
    print('4. Hapus Barang (Delete)');
    print('5. Keluar');
    stdout.write('Pilih menu (1-5): ');

    String pilihan = stdin.readLineSync()?.trim() ?? '';

    switch (pilihan) {
      case '1':
        tambahData(daftar);
        break;
      case '2':
        tampilData(daftar);
        break;
      case '3':
        ubahData(daftar);
        break;
      case '4':
        hapusData(daftar);
        break;
      case '5':
        print('Program selesai. Data tersimpan di $namaFile');
        return;
      default:
        print('Pilihan tidak valid. silahkkan maskkan angka 1-5');
    }
  }
}

List<Barang> bacaData() {
  final file = File(namaFile);

  if (!file.existsSync()) {
    return [];
  }

  final barisList = file.readAsLinesSync();
  return barisList
      .where((baris) => baris.trim().isNotEmpty && baris.split('|').length == 3)
      .map((baris) => Barang.fromTxt(baris))
      .toList();
}

void simpanData(List<Barang> daftar) {
  final file = File(namaFile);
  final isiFile = daftar.map((b) => b.toTxt()).join('\n');
  file.writeAsStringSync(isiFile);
}

void tambahData(List<Barang> daftar) {
  stdout.write('Masukkan Nama Barang: ');
  String nama = stdin.readLineSync()?.trim() ?? '';
  stdout.write('Masukkan Jumlah Barang: ');
  int? jumlah = int.tryParse(stdin.readLineSync()?.trim() ?? '');
  stdout.write('Masukkan Harga Barang (Rp): ');
  int? harga = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (nama.isEmpty || jumlah == null || harga == null) {
    print(
      'Input tidak valid! Pastikan nama tidak kosong, jumlah dan harga berupa angka.',
    );
    return;
  }

  daftar.add(Barang(nama, jumlah, harga));
  simpanData(daftar);
  print('Barang berhasil ditambahkan!');
}

void tampilData(List<Barang> daftar) {
  print('\n--- Daftar Barang Warung ---');
  if (daftar.isEmpty) {
    print('Belum ada data barang.');
    return;
  }

  for (int i = 0; i < daftar.length; i++) {
    final b = daftar[i];
    final subtotal = b.jumlah * b.harga;
    print(
      '${i + 1}. ${b.nama} | Jumlah: ${b.jumlah} | Harga: ${b.harga} | Subtotal: Rp.${subtotal}',
    );
  }
}

void ubahData(List<Barang> daftar) {
  tampilData(daftar);
  if (daftar.isEmpty) return;

  stdout.write('Pilih nomor barang yang ingin diubah: ');
  int? nomor = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (nomor == null || nomor < 1 || nomor > daftar.length) {
    print('Nomor tidak valid!');
    return;
  }

  int index = nomor - 1;
  stdout.write('Nama baru (kosongkan jika tidak ingin diubah)');
  String namaBaru = stdin.readLineSync()?.trim() ?? '';
  stdout.write('Jumlah baru (kosongkan jika tidak ingin diubah)');
  String jumlahInput = stdin.readLineSync()?.trim() ?? '';
  stdout.write('Harga baru (kosongkan jika tidak ingin diubah)');
  String hargaInput = stdin.readLineSync()?.trim() ?? '';

  bool adaPerubahan = false;

  if (namaBaru.isNotEmpty) {
    daftar[index].nama = namaBaru;
    adaPerubahan = true;
  }

  if (jumlahInput.isNotEmpty) {
    int? jumlahBaru = int.tryParse(jumlahInput);
    if (jumlahBaru != null) {
      daftar[index].jumlah = jumlahBaru;
      adaPerubahan = true;
    } else {
      print('Jumlah tidak valid, dilewati.');
    }
  }

  if (hargaInput.isNotEmpty) {
    int? hargaBaru = int.tryParse(hargaInput);
    if (hargaBaru != null) {
      daftar[index].harga = hargaBaru;
      adaPerubahan = true;
    } else {
      print('Jumlah tidak valid, dilewati.');
    }
  }

  if (adaPerubahan) {
    simpanData(daftar);
    print('Data barang berhasil diperbarui');
  } else {
    print('Tidak ada perubahan dilakukan');
  }
}

void hapusData(List<Barang> daftar) {
  tampilData(daftar);
  if (daftar.isEmpty) return;

  stdout.write('Pilih nomor barang yang ingin dihapus: ');
  int? nomor = int.tryParse(stdin.readLineSync()?.trim() ?? '');

  if (nomor == null || nomor < 1 || nomor > daftar.length) {
    print('Nomor tidak valid');
    return;
  }
  final terhapus = daftar.removeAt(nomor - 1);
  simpanData(daftar);
  print('Barang "${terhapus.nama}" berhasil dihapus!');
}
