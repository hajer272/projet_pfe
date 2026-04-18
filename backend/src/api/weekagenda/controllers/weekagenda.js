'use strict';
const weekAgendaService = require('../services/weekagenda');
module.exports = {
    async create(ctx){
        const {weekStartDate, DoctorId} = ctx.request.body.data;//parametre li bech yt7at fl postman
        try{
            const agenda = await weekAgendaService.createWeekAgenda({weekStartDate, DoctorId});
            ctx.send({data: agenda});
        }catch (err){
            ctx.throw(400, err.message);
        }
    },
      async publish(ctx){
        // Récupérer l'ID depuis l'URL (:id) ou le corps de la requête
        const id = ctx.params.id || ctx.request.body.data?.weekAgendaId || ctx.request.body.data?.weekagendaId;
        
        try{
            if (!id) throw new Error("L'ID de l'agenda est requis dans l'URL (ex: /api/weekagenda/5/publish)");
            
            const agenda = await weekAgendaService.publishAgenda({ weekAgendaId: id });
            ctx.send({data: agenda});
        }catch (err){
            ctx.throw(400, err.message);
        }
    },
      async availableSlots(ctx){
        const {DoctorId, date} = ctx.query;
        if(!DoctorId || !date){
            return ctx.throw(400, 'DoctorId et date sont requis');
        }
        try{
            const slots = await weekAgendaService.getAvailableSlots({DoctorId, date});
            ctx.send({data: slots});
        }catch (err){
            ctx.throw(400, err.message);
        }
    },
      async doctorAgenda(ctx){
        const DoctorId = ctx.params.DoctorId;
        try{
            const agenda = await weekAgendaService.getDoctorAgenda({DoctorId});
            ctx.send({data: agenda});
        }catch (err){
            ctx.throw(400, err.message);
        }
    },
}