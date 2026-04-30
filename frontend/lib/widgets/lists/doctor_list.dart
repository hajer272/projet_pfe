import 'package:flutter/material.dart';
import '../../services/doctor/doctor_service.dart';
import '../../core/service/api_service.dart';
import '../../views/patient/doctor_booking_view.dart';

class DoctorList extends StatelessWidget {
  final int? limit;
  const DoctorList({super.key, this.limit});

  @override
  Widget build(BuildContext context) {
    final String baseUrl = ApiService().hostUrl;// Récupération de l'URL de base depuis ApiService

    return FutureBuilder<List<dynamic>>(
      future: DoctorService().getDoctors(),// Appel du service pour récupérer la liste des médecins
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(20.0),
            child: CircularProgressIndicator(),
          ));
        }
        
        final doctors = snapshot.data ?? [];
        final displayList = limit != null && doctors.length > limit! 
            ? doctors.sublist(0, limit) 
            : doctors;

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: displayList.length,
          itemBuilder: (context, index) {
            final doc = displayList[index];
            final attr = doc['attributes'] ?? doc;
            
            // Gestion de l'URL de l'image
            String? imageUrl;
            if (attr['photo_profile'] != null && attr['photo_profile']['data'] != null) {
              imageUrl = baseUrl + attr['photo_profile']['data']['attributes']['url'];
            }

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DoctorBookingView(doctor: doc),
                    ),
                  );
                },
                leading: CircleAvatar(
                  backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                  child: imageUrl == null ? const Icon(Icons.person) : null,
                ),
                title: Text(
                  attr['nom'] != null 
                    ? (attr['nom'].toString().startsWith('Dr') 
                        ? (attr['nom'].toString().startsWith('Dr.') ? attr['nom'] : 'Dr. ${attr['nom'].toString().substring(2).trim()}')
                        : 'Dr. ${attr['nom']}')
                    : 'Sans Nom', 
                  style: const TextStyle(fontWeight: FontWeight.bold)
                ),
                subtitle: Text(attr['speciality'] ?? 'Généraliste'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              ),
            );
          },
        );
      },
    );
  }
}
