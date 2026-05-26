import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:projet_pfe/providers/chat_provider.dart';
import 'package:projet_pfe/views/chat/patient_doctor_chat_screen.dart';

class ConversationsListView extends StatefulWidget {
  final String userId;
  final bool isDoctor;

  const ConversationsListView({
    super.key,
    required this.userId,
    required this.isDoctor,
  });

  @override
  State<ConversationsListView> createState() => _ConversationsListViewState();
}

class _ConversationsListViewState extends State<ConversationsListView> {

  @override
  Widget build(BuildContext context) {
    print("DEBUG: Loading conversations for userId=${widget.userId}, isDoctor=${widget.isDoctor}");
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Discussions", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary_color,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: context.read<ChatProvider>().getMyConversations(widget.userId, isDoctor: widget.isDoctor),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("Erreur de chargement: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            print("DEBUG: No conversations found in Firestore for userId=${widget.userId}");
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 15),
                  const Text("Aucune discussion pour le moment", style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 10),
                  const Text(
                    "Les discussions apparaissent ici une fois la consultation activée.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final conv = docs[index].data() as Map<String, dynamic>;
              final convId = docs[index].id;
              
              // Si je suis docteur, le destinataire est le patient, et inversement
              final displayName = widget.isDoctor ? conv['patientName'] : conv['doctorName'];
              final lastMsg = conv['lastMessage'] ?? "";
              final time = conv['lastMessageTime'] as Timestamp?;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary_color.withOpacity(0.1),
                  child: Text(
                    displayName != null && displayName.isNotEmpty ? displayName[0].toUpperCase() : "?",
                    style: const TextStyle(color: AppColors.primary_color, fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  widget.isDoctor 
                    ? (displayName ?? "Patient") 
                    : (displayName != null && displayName.startsWith("Dr.") ? displayName : "Dr. ${displayName ?? "Médecin"}"),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  lastMsg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                trailing: time != null 
                  ? Text(_formatTime(time.toDate()), style: const TextStyle(fontSize: 12, color: Colors.grey))
                  : null,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PatientDoctorChatScreen(
                        conversationId: convId,
                        senderId: widget.isDoctor ? "D_${widget.userId}" : "P_${widget.userId}",
                        receiverName: widget.isDoctor 
                          ? (displayName ?? "Patient") 
                          : (displayName != null && displayName.startsWith("Dr.") ? displayName : "Dr. ${displayName ?? "Médecin"}"),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    if (date.day == now.day && date.month == now.month && date.year == now.year) {
      return "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
    }
    return "${date.day}/${date.month}";
  }
}
