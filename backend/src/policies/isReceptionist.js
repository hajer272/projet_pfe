module.exports = async (ctx, next) => {
    const user = ctx.state.user;
    
    const staffRoles = ['receptionist', 'Receptionist', 'admin', 'Admin'];
    
    if (!user || !staffRoles.includes(user.user_role)) {
        const msg = "Action refusée: vous n'êtes pas un réceptionniste";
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
    
    console.log(`Accès autorisé: le réceptionniste '${user.username}' effectue une action.`);
    return true;
};
