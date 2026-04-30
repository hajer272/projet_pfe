const jwt = require('jsonwebtoken');//jwt est une bibliothèque pour générer et vérifier les tokens JWT (JSON Web Tokens)
const JWT_SECRET = process.env.JWT_SECRET || "secret";//JWT_SECRET est la clé secrète utilisée pour signer les tokens JWT,
//  elle doit être définie dans les variables d'environnement pour des raisons de sécurité, mais une valeur par défaut est fournie pour le développement.
module.exports = async (ctx, next) => {//ce middleware est utilisé pour protéger les routes qui nécessitent une authentification,
//  il vérifie la présence et la validité du token JWT dans l'en-tête Authorization de la requête
  const authHeader = ctx.request.header.authorization;//ctx.request.header.authorization contient la valeur de l'en-tête Authorization de la requête,
  // qui doit être au format "Bearer
if (!authHeader) {//si aucun en-tête Authorization n'est présent, on renvoie une réponse non autorisée
    console.log("Middleware JWT : pas de token");
    ctx.status = 401;//ctx.status = 401 envoie une réponse HTTP avec le statut 401 Unauthorized au client
    ctx.body = { message: "No token" };//ctx.body = { message: "No token" } envoie une réponse JSON au client 
    // avec un message d'erreur indiquant qu'aucun token n'a été fourni
    return;
  }

  const token = authHeader.split(" ")[1];//authHeader.split(" ")[1] extrait le token JWT de l'en-tête Authorization, qui est au format "Bearer
  if (!token) {
    console.log("Middleware JWT : token mal formaté");//si l'en-tête Authorization est présent mais ne contient pas de token valide,
    //  on renvoie une réponse non autorisée
    ctx.status = 401;
    ctx.body = { message: "Token invalid" };//ctx.body = { message: "Token invalid" } envoie une réponse JSON au client 
    // avec un message d'erreur indiquant que le token est invalide
    return;
  }

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    const userId = typeof decoded === 'object' && decoded !== null ? decoded.id : null;

    console.log("Middleware JWT - Decoded userId:", userId);

    if (!userId) {
      console.log("Middleware JWT : id utilisateur manquant dans token");
      ctx.status = 401;
      ctx.body = { message: "Token invalid" };
      return;
    }

    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ 
      where: { 
        $or: [
          { id: userId },
          { documentId: userId }
        ]
      } 
    });

    if (!user) {
      console.log("Middleware JWT : Utilisateur non trouvé dans la DB pour ID:", userId);
      return false;
    }

    console.log("USER FROM DB found:", user.username, "Role:", user.user_role);
    
    ctx.state.user ={
      id: user.id,
      documentId: user.documentId,
      username: user.username,
      email: user.email,
      user_role: user.user_role,
    };
    return true;
  }catch(err){
    console.log("JWT ERROR:", err.message);
    return false;
  }
};