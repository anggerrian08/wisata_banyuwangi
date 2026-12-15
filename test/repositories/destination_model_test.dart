import 'package:flutter_test/flutter_test.dart';

import '../helpers/sample_data.dart';
import 'package:katalog_wisata_banyuwangi/models/destination_model.dart';

void main() {
  group('DestinationModel', () {
    test('toMap lalu fromMap menghasilkan objek yang sama', () {
      final original = sampleDestination(id: 3, imageUrl: 'https://x.test/a.jpg');
      final restored = DestinationModel.fromMap(original.toMap());
      expect(restored, original);
    });

    test('fromMap memakai nama kolom ticket_price', () {
      final model = DestinationModel.fromMap({
        'id': 1,
        'name': 'Kawah Ijen',
        'category': 'Alam',
        'location': 'Licin',
        'ticket_price': 100000,
        'description': '',
        'image_url': null,
      });
      expect(model.ticketPrice, 100000);
    });

    test('copyWith hanya mengubah field yang diberikan', () {
      final a = sampleDestination(id: 1);
      final b = a.copyWith(name: 'Nama Baru', ticketPrice: 5000);
      expect(b.name, 'Nama Baru');
      expect(b.ticketPrice, 5000);
      expect(b.id, 1);
      expect(b.category, a.category);
    });
  });
}
