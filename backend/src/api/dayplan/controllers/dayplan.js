'use strict';



const service= require('../services/dayplan');

module.exports ={
    async create(ctx){
        const result = await service.createDay(ctx.request.body.data);
        ctx.send({data: result});
    },
      async getByDate(ctx){
        const {date} = ctx.query;
        const result = await service.getByDate(date);
        ctx.send({data: result});
    },
}
