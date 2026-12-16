import 'package:katalog_wisata_banyuwangi/models/destination_model.dart';

DestinationModel sampleDestination({
  int? id,
  String name = 'Pantai Pulau Merah',
  String category = 'Pantai',
  String location = 'Pesanggaran',
  int ticketPrice = 10000,
  String description = 'Pantai berpasir merah.',
  String? imageUrl,
}) {
  return DestinationModel(
    id: id,
    name: name,
    category: category,
    location: location,
    ticketPrice: ticketPrice,
    description: description,
  );
}
