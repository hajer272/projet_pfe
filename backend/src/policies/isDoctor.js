module.exports = async (ctx, next) => {
    const user = ctx.state.user;
    const allowedRoles = ['doctor', 'Doctor', 'admin', 'Admin'];
    
    if (!user || !allowedRoles.includes(user.user_role)) {
        const msg = "Action refusée: vous n'êtes pas un docteur";
        console.log(msg);
        ctx.status = 403;
        ctx.body = {
            data: null,
            error: {
                status: 403,
                name: "Forbidden",
                message: msg,
                details: {}
            }
        };
        return false;
    }
    
    console.log(`Accès autorisé: le docteur '${user.username}' effectue une action.`);
    return true;
};
