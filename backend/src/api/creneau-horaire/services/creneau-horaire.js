'use strict';

module.exports = {
  async checkDuplicate(dayPlanId, startTime, endTime, excludeId = null) {//k nebda bech naaml creation f dayplan f timeslot bch naaml aw9at check hedhy bech ntesty k nzyd intervale mwjoud ygoli la myduplikich
    const where = {
      dayplan: { id: parseInt(dayPlanId) },
      startTime,
      endTime,
    };
    if (excludeId) {
      where.id = { $ne: parseInt(excludeId) };
    }
    const existing = await strapi.db.query('api::creneau-horaire.creneau-horaire').findOne({
      where
    });
    if (existing) {
      throw new Error(
        `Un créneau de ${startTime} à ${endTime} existe déjà sur ce jour.` +
        `Veuillez choisir une autre plage horaire.`
      );
    }
  },
  async createSlot(data) {//creation mtta time l bch nzidou
    await module.exports.checkDuplicate(data.dayplan, data.startTime, data.endTime);//check 5atr m lzmch ybdou mwjoudin
    return await strapi.db.query('api::creneau-horaire.creneau-horaire').create({
      data: {
        ...data,
        isActive: true
      },
      populate: ['dayplan', 'rendez_vous']
    });
  },
  async updateSlot(id, data) {
    if (data.startTime || data.endTime) {
      const curent = await strapi.db.query('api::creneau-horaire.creneau-horaire').findOne({
        where: { id },
        populate: ['dayplan']
      });
      const dayPlanId = data.dayplan ?? current.dayplan?.id;
      const startTime = data.startTime ?? current.startTime;
      const endTime = data.endTime ?? current.endTime;
      await module.exports.checkDuplicate(dayPlanId, startTime, endTime, id);//dima test aala duplication
    }
    return await strapi.db.query('api::creneau-horaire.creneau-horaire').update({
      where: { id },
      data,
      populate: ['dayplan', 'rendez_vous']
    });
  },
  async deleteSlot(id) {
    return await strapi.db.query('api::creneau-horaire.creneau-horaire').delete({
      where: { id }
    });
  }

};
