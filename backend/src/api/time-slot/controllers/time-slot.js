'use strict';

const dayplan = require('../../dayplan/services/dayplan');
const service = require('../services/time-slot');

/**
 * Convertit HH:mm en HH:mm:ss.SSS pour la compatibilité Strapi
 */
const formatTime = (time) => {
  if (time && typeof time === 'string' && time.length === 5 && time.includes(':')) {
    return `${time}:00.000`;
  }
  return time;
};

module.exports = {
  async create(ctx) {
    try{
      const data = ctx.request.body.data;
      if (data) {
        data.startTime = formatTime(data.startTime);
        data.endTime = formatTime(data.endTime);
      }

      if(!data.dayplan || isNaN(parseInt(data.dayplan))){//si champ dayplan mehouch numerique
        return ctx.badRequest(
          'Le champ dayplan doit ètre l\'ID numérique d\'un DayPlan existant,'+
          'pas une date. Exemple : {"dayplan": 5}'
        );
      }
      const dayPlan = await strapi.db.query('api::dayplan.dayplan').findOne({//nlwj aala nhar mou3ayen
        where: {id: parseInt(data.dayplan)}
      });
      if(!dayPlan){
        return ctx.badRequest(`DayPlan ID ${data.dayplan} introuvable`);
      }
      if (dayPlan.dayType === 'Off'){//kif ybda dayoff m njmch nzyd fyh
        return ctx.badRequest(
          `Ce jour(${dayPlan.dayOfWeek} ${dayPlan.data}) est fermé (Off).`+
          `Impossible d'y créer un créneau.`
        );
      }
      const result = await service.createSlot({
        ...data,
        dayplan:parseInt(data.dayplan)
      });
      ctx.send({data: result});

    }catch(err){
      ctx.badRequest(err.message);
    }
  },
  async update(ctx){
    const {id} = ctx.params;
    try{
      const data = ctx.request.body.data;
      if (data) {
        data.startTime = formatTime(data.startTime);
        data.endTime = formatTime(data.endTime);
      }
      const result = await service.updateSlot(id, data);
      ctx.send({data: result});
    }catch(err){
      ctx.badRequest(err.message);
    }
  },
  async delete(ctx){
    const{id} = ctx.params;
    try{
      await service.deleteSlot(id);
      ctx.send({message: 'Créneau supprimé.'});
    }catch(err){
      ctx.badRequest(err.message);
    }
  }

};
