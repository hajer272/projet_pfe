'use strict';

module.exports = {
  async createDay(data) {
    return await strapi.db.query('api::plan-journee.plan-journee').create({
      data: {
        ...data,//bech ye5ou nfs data naaml ...
        publishedAt: new Date(),
      },
      populate: { time_slots: true, week_agenda: true },
    });
  },

  async getByDate(date) {
    return await strapi.db.query('api::plan-journee.plan-journee').findMany({
      where: { date },
      populate: { time_slots: true, week_agenda: true },
    });
  },
};
