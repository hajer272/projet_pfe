const firebaseService = require('../../../firebase/firebase.service');

async function sendMessage(data){
    const db = firebaseService.getFirestore();
    const { conversationId, senderUid, content } = data;
    const messageRef = db
    .collection('conversations')
    .doc(String(conversationId))
    .collection('messages').doc();

    const newMessage = {
        text,
        senderId,
        type,
        createdAt: new Date(),
    };
    await messageRef.set(newMessage);

    await db.collection('conversations')
    .doc(String(conversationId))
    .set({
        lastMessage: content,
        lastMessageAt: new Date()
    }, { merge: true });
    }
    async function getMessages(conversationId){
        try{
            const db = firebaseService.getFirestore();
            
            console.log("Fetch messages for:", conversationId);
            const snapshot = await db
            .collection('conversations')
            .doc(String(conversationId))
            .collection('messages')
            .get();

            if (snapshot.empty) {
                console.log("No messages found");
                return [];
            }
            return snapshot.docs.map(doc => ({ 
                id: doc.id,
                 ...doc.data() 
                }));
        }catch(error){
            console.error("getMessages ERROR:", error);
            throw error;
        }
}
async function getMessagesById(conversationId, messageId){
    try{
        const db = firebaseService.getFirestore();
        const doc = await db
        .collection('conversations')
        .doc(String(conversationId))
        .collection('messages')
        .doc(String(messageId))
        .get();
        if (!doc.exists) {
            console.log("Message not found");
            return null;
        }
        return { id: doc.id, ...doc.data() };
    }catch(error){
        console.error("getMessagesById ERROR:", error);
        throw error;
    }
}
async function deleteMessage(conversationId, messageId){
    try{
        const db = firebaseService.getFirestore();
        await db
        .collection('conversations')
        .doc(String(conversationId))
        .collection('messages')
        .doc(String(messageId))
        .delete();
    }catch(error){
        console.error("deleteMessage ERROR:", error);
        throw error;
    }
}
module.exports = {
    sendMessage,
    getMessages,
    getMessagesById,
    deleteMessage,
};