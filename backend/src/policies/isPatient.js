module.exports = async (ctx, next) => {
    const user = ctx.state.user;
    
    if (!user || (user.user_role !== 'patient' && user.user_role !== 'Patient')) {
        const msg = "Action refusée: vous n'êtes pas un patient";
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
    
    console.log(`Accès autorisé: le patient '${user.username}' effectue une action.`);
    return true;
};
