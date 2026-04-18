module.exports = async (ctx, next) => {
    const user = ctx.state.user;
    
    if (!user || (user.user_role !== 'doctor' && user.user_role !== 'Doctor')) {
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
