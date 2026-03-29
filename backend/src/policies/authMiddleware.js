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
    const decoded = jwt.verify(token, JWT_SECRET);//jwt.verify(token, JWT_SECRET) vérifie la validité du token JWT en utilisant la clé secrète JWT_SECRET,
    //  et retourne les données décodées du token si celui-ci est valide, ou lance une erreur si le token est invalide ou expiré
    const userId = typeof decoded === 'object' && decoded !== null ? decoded.id : null;//on vérifie que decoded est un objet et qu'il contient une propriété id,
    //  sinon on considère que le token est invalide

    if (!userId) {//si le token est valide mais ne contient pas d'id utilisateur, on renvoie une réponse non autorisée
      console.log("Middleware JWT : id utilisateur manquant dans token");//si le token est valide mais ne contient pas d'id utilisateur,
      //  on renvoie une réponse non autorisée
      ctx.status = 401;
      ctx.body = { message: "Token invalid" };//ctx.body = { message: "Token invalid" } envoie une réponse JSON au client
      //  avec un message d'erreur indiquant que le token est invalide
      return;
    }

    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { id: userId } });//strapi.db.query("plugin::users-permissions.user")
    // .findOne({ where: { id: userId } }) effectue une requête à la base de données pour trouver un utilisateur avec l'id correspondant à celui extrait du token JWT,
    //  en utilisant le système de requêtes de Strapi pour accéder à la table des utilisateurs gérée par le plugin users-permissions
    if (!user) {
  
      return false;//si aucun utilisateur n'est trouvé avec l'id extrait du token, on considère que le token est invalide et on renvoie une réponse non autorisée
    }

    console.log("USER FROM DB:",user);
    // on considère que l'authentification est réussie, on peut stocker les informations de l'utilisateur dans ctx.state
    // .user pour les utiliser dans les routes protégées
    ctx.state.user ={
      id: user.id,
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