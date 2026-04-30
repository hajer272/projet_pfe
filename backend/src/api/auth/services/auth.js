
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
      });

    console.log("user created:", user.id);
    //enregistrement dans les deux tables : user et patient
    try {
      const profile = await strapi.entityService.create(//profile hya table patient
        "api::patient.patient",
        {
          data: {
            address: address || null,
            phone: phone || null,
            user: user.id,//relation entre les deux tables, user.id est la clé étrangère dans la table patient
          },
        }
      );

      console.log("Profile created for user:", profile);
    } catch (err) {
      console.error("failed to create:", err.message);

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
    if (user.user_role === "doctor") {
      profile = await strapi.db
        .query("api::doctor.doctor")
        .findOne({
          where: { user: { id: userId } },
        });
    } else {
      profile = await strapi.db
        .query("api::patient.patient")
        .findOne({
          where: { user: { id: userId } },
          populate: ["user"],
        });
    }

    return { user, profile };
  },

  // --- Update profile ---
  async updateProfile(userId, { email, username, address, phone }) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
    if (!user) throw new Error("Utilisateur non trouvé");
    let updateUser = null;
    if (email && email !== user.email) {
      const existing = await strapi.db
        .query("plugin::users-permissions.user")
        .findOne({ where: { email } });
      if (existing) throw new Error("Email déjà utilisé");

      const updateUser = await strapi.db.query("plugin::users-permissions.user").update({
        where: { id: userId },
        data: { email: email || user.email, username: username || user.username },
      });
    }

    // Récupère le profile patient
    const profile = await strapi.db
      .query("api::patient.patient")
      .findOne({ where: { user: userId } });

    let updatePatient = null;

    if (profile) {
      updatePatient = await strapi.db
        .query("api::patient.patient")
        .update({
          where: { id: profile.id },
          data: {
            address: address ?? profile.address,
            phone: phone ?? profile.phone,
          },
        });
    }

    return { updateUser, updatePatient };
  }
};