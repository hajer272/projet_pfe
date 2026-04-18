const messageService = require('../services/message');

module.exports = {
    async createMessage(ctx){
        await messageService.sendMessage(ctx.request.body);
     ctx.send({ message: "Message envoyé avec succès" });
    },

    async findByConversation(ctx){
        const { conversationId } = ctx.params;
        const messages = await messageService.getMessages(conversationId);
        ctx.send(messages);
    },

    async findOne(ctx){
        try{
        const {conversationId, id} = ctx.params;
        console.log("conversationId:", conversationId);
        console.log("messageId:", id);
        const message = await messageService.getMessagesById(conversationId, id);
        ctx.send(message);
        }catch(error){
            console.error("ERROR:", err);
            ctx.throw(500, error.message);
        }
    },

    async deleteMessage(ctx){
        const { conversationId, id } = ctx.params;
        await messageService.deleteMessage(conversationId, id);
        ctx.send({ message: "Message supprimé avec succès" });

    }
}