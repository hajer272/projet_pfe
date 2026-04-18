module.exports = async (ctx) => {
    const user = ctx.state.user;
    if(!user || user.user_role !== 'admin'){
        const msg = "Action refusée: vous n'avez pas admin";
        console.log (msg);
        ctx.status = 403;
        ctx.body = {
            data :null,
            errors :{
                status:403,
                name:"Forbidden",
                message:msg,
                details: {

                }
            }
        };
        return false;
    }
    console.log("Accés autorisé: admin '${user.username}' effectue une action.");
    return true;



}