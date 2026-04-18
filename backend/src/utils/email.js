const path = require('path');
require('dotenv').config({
  path: path.resolve(__dirname, '../../.env'), // chemin vers ton .env
  debug: true
});
const nodemailer = require('nodemailer');
const crypto = require('crypto');

// Vérification que les variables sont chargées
if (!process.env.SMTP_USER || !process.env.SMTP_PASSWORD) {
  throw new Error('Les variables SMTP_USER ou SMTP_PASSWORD ne sont pas définies dans .env');
}
console.log("SMTP_USER:", process.env.SMTP_USER);
console.log("SMTP_PASSWORD:", process.env.SMTP_PASSWORD);

// Crée le transporter Nodemailer
const transporter = nodemailer.createTransport({
  host: 'smtp.gmail.com',
  port: 587,
  secure: false, // STARTTLS
  auth: {
    user: process.env.SMTP_USER,
    pass: process.env.SMTP_PASSWORD
  }
});

// Vérifie la connexion SMTP
transporter.verify((error, success) => {
  if (error) {
    console.error("SMTP ERROR:", error);
  } else {
    console.log("SMTP Server is ready to take our messages");
  }
});

// Fonction d'envoi d'email
async function sendEmail(to, subject, text) {
  try {
    const info = await transporter.sendMail({
      from: process.env.SMTP_USER,
      to,
      subject,
      text
    });
    console.log("Email sent:", info.messageId);
    return info;
  } catch (err) {
    console.error("Error sending email:", err);
    throw new Error("Erreur lors de l'envoi de l'email");
  }
}

module.exports = {
  sendEmail
};