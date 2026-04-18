'use strict';

const appointmentService = require('../services/appointment');

module.exports = {
  async create(ctx) {
    const { timeSlotId, DoctorId, type, notes } = ctx.request.body.data;
    const userAuthId = ctx.state.user.id;

    try {
      const appointment = await appointmentService.createAppointment({
        userAuthId,
        timeSlotId,
        DoctorId,
        type,
        notes
      });
      ctx.send({ data: appointment });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async update(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;
    const data = ctx.request.body.data;

    try {
      const updated = await appointmentService.updateAppointment(appointmentId, userAuthId, data);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async cancel(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;

    try {
      const updated = await appointmentService.cancelAppointment(appointmentId, userAuthId);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async myAppointments(ctx) {
    const userAuthId = ctx.state.user.id;

    try {
      const appointments = await appointmentService.myAppointments(userAuthId);
      ctx.send({ data: appointments });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },
};