
const jwt = require("jsonwebtoken");
const JWT_SECRET = process.env.JWT_SECRET || "secret";
const crypto = require("crypto");
module.exports = {
  // --- Inscription ---
  async registerUser(data) {
    const { username, email, password, address, phone } = data;

    const emailLower = email.toLowerCase();
    const existing = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email: emailLower } });

    if (existing) {
      throw new Error("Email déjà existant");
    }

    const role = await strapi.db
      .query("plugin::users-permissions.role")
      .findOne({ where: { type: "authenticated" } });

    const user = await strapi
      .plugin("users-permissions")
      .service("user")
      .add({
        username,
        email: emailLower,
        password,
        role: role.id,
        user_role: "patient",
        confirmed: true, // L'utilisateur est confirmé automatiquement
      });

    console.log("user created:", user.id);
    //enregistrement dans les deux tables : user et patient
    try {
      const profile = await strapi.entityService.create(
        "api::patient.patient",
        {
          data: {
            adresse: address || "",
            telephone: phone || "",
            user: user.id,
            publishedAt: new Date(), // Optionnel si draftAndPublish est false, mais recommandé
          },
        }
      );

      console.log("Profile created for user:", profile.id);

      // --- Envoi de l'email de bienvenue (Non-bloquant) ---
      const { sendEmail } = require("../../../utils/email");
      sendEmail(
        emailLower,
        "Bienvenue sur notre plateforme",
        `Bonjour ${username},\n\nVotre compte a bien été créé.\nVous pouvez dès à présent vous connecter et prendre vos rendez-vous.\n\nCordialement,`
      ).then(() => {
        console.log("Email de bienvenue envoyé à:", emailLower);
      }).catch((emailErr) => {
        console.error("Erreur lors de l'envoi de l'email de bienvenue:", emailErr.message);
      });

    } catch (err) {
      console.error("Failed to create patient profile:", err.message);
      // Rollback: Supprimer l'utilisateur si la création du profil échoue
      await strapi.db.query("plugin::users-permissions.user").delete({
        where: { id: user.id }
      });
      throw new Error("Erreur lors de la création du profil patient : " + err.message);
    }

    return user;
  },

  // --- Connexion ---
  async loginUser({ email, password }) {
    const emailLower = email.toLowerCase();
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email: emailLower } });

    if (!user) {
      throw new Error("Utilisateur non trouvé");
    }

    const valid = await strapi
      .plugin("users-permissions")
      .service("user")
      .validatePassword(password, user.password);

    if (!valid) {
      throw new Error("Mot de passe incorrect");
    }

    const token = jwt.sign(
      { id: user.id, user_role: user.user_role },
      JWT_SECRET,
      { expiresIn: "7d" }
    );

    return { token, user };
  },

  // --- Reset password ---
  async resetPassword(token, newPassword) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { resetPasswordToken: token } });

    if (!user) throw new Error("Token invalide");

    await strapi.plugin("users-permissions").service("user").edit(user.id, {
      password: newPassword,
    });

    await strapi.db.query("plugin::users-permissions.user").update({
      where: { id: user.id },
      data: { resetPasswordToken: null },
    });

    return { message: "Mot de passe réinitialisé avec succès" };
  },

  // --- Change password ---
  async changePassword(userId, oldPassword, newPassword) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });

    if (!user) throw new Error("Utilisateur introuvable");

    const valid = await strapi
      .plugin("users-permissions")
      .service("user")
      .validatePassword(oldPassword, user.password);

    if (!valid) throw new Error("Ancien mot de passe incorrect");

    await strapi.plugin("users-permissions").service("user").edit(userId, {
      password: newPassword,
    });

    return { message: "Mot de passe changé avec succès" };
  },

  // --- Forgot password ---
  async forgotPassword(email) {
    const { sendEmail } = require("../../../utils/email");

    const emailLower = email.toLowerCase();
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email: emailLower } });

    if (!user) throw new Error("Utilisateur non trouvé");

    const token = crypto.randomBytes(32).toString("hex");

    await strapi.db.query("plugin::users-permissions.user").update({
      where: { id: user.id },
      data: { resetPasswordToken: token },
    });

    const resetLink = `${process.env.FRONTEND_URL}/?token=${token}`;

    try {
      await sendEmail(
        email,
        "Réinitialisation de votre mot de passe",
        `Hello ${user.username}, \n\n Cliquez sur ce lien : ${resetLink}`
      );

      return { message: "Email de réinitialisation envoyé" };
    } catch (err) {
      console.error(err);
      throw new Error("Erreur lors de l'envoi de l'email");
    }
  },

  // --- Get profile ---
  async getMe(userId) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({
        where: { id: userId },
        populate: ["role"],
      });

    if (!user) throw new Error("Utilisateur non trouvé");

    let profile = null;
    console.log(`DEBUG: getMe - Looking for profile for user ID: ${userId}, Role: ${user.user_role}`);
    
    if (user.user_role === "doctor" || user.user_role === "Doctor") {
      profile = await strapi.db.query("api::docteur.docteur").findOne({
        where: {
          user: {
            $or: [
              { id: isNaN(userId) ? undefined : parseInt(userId) },
              { documentId: userId },
              { documentId: user.documentId }
            ]
          }
        },
        populate: ['categorie']
      });
    } else {
      profile = await strapi.db.query("api::patient.patient").findOne({
        where: {
          user: {
            $or: [
              { id: isNaN(userId) ? undefined : parseInt(userId) },
              { documentId: userId },
              { documentId: user.documentId }
            ]
          }
        },
        populate: ['user'],
      });
    }

    if (profile) {
      console.log(`DEBUG: getMe - Profile found: ${profile.id}`);
    } else {
      console.warn(`DEBUG: getMe - NO PROFILE FOUND for user ${userId}`);
    }

    return { user, profile };
  },

  // --- Update profile ---
  async updateProfile(userId, { email, username, address, phone }) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
    if (!user) throw new Error("Utilisateur non trouvé");

    if (email && email.toLowerCase() !== user.email.toLowerCase()) {
      const existing = await strapi.db
        .query("plugin::users-permissions.user")
        .findOne({ where: { email: email.toLowerCase() } });
      if (existing) throw new Error("Email déjà utilisé");
    }

    const updatedUser = await strapi.db.query("plugin::users-permissions.user").update({
      where: { id: userId },
      data: {
        email: email ? email.toLowerCase() : user.email,
        username: username || user.username,
      },
    });

    let updatedProfile = null;

    if (user.user_role === "doctor" || user.user_role === "Doctor") {
      const docProfile = await strapi.db
        .query("api::docteur.docteur")
        .findOne({ where: { user: userId } });
      if (docProfile) {
        updatedProfile = await strapi.db
          .query("api::docteur.docteur")
          .update({
            where: { id: docProfile.id },
            data: {
              adresse: address ?? docProfile.adresse,
              telephone: phone ?? docProfile.telephone,
            },
          });
      }
    } else {
      const patProfile = await strapi.db
        .query("api::patient.patient")
        .findOne({ where: { user: userId } });
      if (patProfile) {
        updatedProfile = await strapi.db
          .query("api::patient.patient")
          .update({
            where: { id: patProfile.id },
            data: {
              adresse: address ?? patProfile.adresse,
              telephone: phone ?? patProfile.telephone,
            },
          });
      }
    }

    return { user: updatedUser, profile: updatedProfile };
  },

  async deleteAccount(userId) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });

    if (!user) throw new Error("Utilisateur non trouvé");

    // 1. Supprimer le profil associé (Patient ou Docteur)
    if (user.user_role === "doctor") {
      await strapi.db.query("api::docteur.docteur").delete({
        where: { user: userId },
      });
    } else {
      await strapi.db.query("api::patient.patient").delete({
        where: { user: userId },
      });
    }

    // 2. Supprimer l'utilisateur
    await strapi.db.query("plugin::users-permissions.user").delete({
      where: { id: userId },
    });

    return { success: true };
  }
};
