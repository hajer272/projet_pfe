module.exports = async (ctx, next) => {
    const user = ctx.state.user;
    const staffRoles = ['admin', 'doctor', 'receptionist', 'Admin', 'Doctor', 'Receptionist'];
    
    if (!user || !staffRoles.includes(user.user_role)) {
        const msg = "Action refusée: accès réservé au personnel de la clinique";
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
    
    return true;
};
