const authService = require('../services/auth');//doit correspondre au fichier auth.js dans services

module.exports = {
  // --- Inscription ---
  async register(ctx) {//ctx contient la requete et la reponse
    try {
      const user = await authService.registerUser(ctx.request.body);//ctx.request.body contient les données envoyées par le client (username, email, password)
      ctx.send(user);//ctx.send() envoie la réponse au client avec les données de l'utilisateur créé
    } catch (err) {//en cas d'erreur, on renvoie une réponse avec le message d'erreur
      ctx.badRequest(err.message);
    }
  },

  // --- Connexion / login ---
  async login(ctx) {
    try {
      const data = await authService.loginUser(ctx.request.body);
      ctx.send(data);
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  // --- Réinitialisation du mot de passe ---
  async resetPassword(ctx) {
    try {
      const { token, password } = ctx.request.body;//token est le token de réinitialisation envoyé par email, password est le nouveau mot de passe
      if (!token || !password) {
        return ctx.badRequest("Token et nouveau mot de passe requis");
      }

      const data = await authService.resetPassword(token, password);//le service de réinitialisation du mot de passe vérifie le token et met à jour le mot de passe
      ctx.send(data);//envoie une réponse au client avec un message de succès ou d'erreur
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  // --- Changement de mot de passe ---
  async changePassword(ctx) {
    try {
      const user = ctx.state.user; // utilisateur connecté
      if (!user) {//si aucun utilisateur n'est connecté, on renvoie une réponse non autorisée
        return ctx.unauthorized("Utilisateur non connecté");//ctx.unauthorized() envoie une réponse 401 Unauthorized au client
      }

      const { oldPassword, newPassword } = ctx.request.body;
      if (!oldPassword || !newPassword) {//si l'ancien mot de passe ou le nouveau mot de passe n'est pas fourni, on renvoie une réponse avec un message d'erreur
        return ctx.badRequest("Ancien mot de passe et nouveau mot de passe requis");
      }

      await authService.changePassword(user.id, oldPassword, newPassword);//le service de changement de mot de passe vérifie l'ancien mot de passe et met à jour le nouveau mot de passe
      ctx.send({ message: "Mot de passe changé avec succès" });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
  async forgotPassword(ctx){
    try{
      await authService.forgotPassword(ctx.request.body.email);
      ctx.send({message: "Email de réinitialisation envoyé "});
    }catch(err){
      ctx.badRequest(err.message);
    }
  }
,
async getMe(ctx) {
  try {
    const user = ctx.state.user;
    if (!user) return ctx.unauthorized("Utilisateur non connecté");
    const data = await authService.getMe(user.id);
    ctx.send(data);
  } catch (err) {
    ctx.badRequest(err.message);
  }
},

async updateProfile(ctx) {
  try {
    const user = ctx.state.user;
    if (!user) return ctx.unauthorized("Utilisateur non connecté");

    // Appelle la fonction correctement avec la casse exacte
    const updated = await authService.updateProfile(user.id, ctx.request.body);//id d'apres token et ctx.request.body contient les données à mettre à jour (email, username)
    ctx.send(updated);
  } catch (err) {
    ctx.badRequest(err.message);
  }
},

async deleteAccount(ctx) {
  try {
    const user = ctx.state.user;
    if (!user) return ctx.unauthorized("Utilisateur non connecté");

    await authService.deleteAccount(user.id);
    ctx.send({ message: "Compte supprimé avec succès" });
  } catch (err) {
    ctx.badRequest(err.message);
  }
}
};
