const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::appointment.appointment', ({ strapi }) => ({
  async find(ctx) {
    try {
      const appointments = await strapi.entityService.findMany('api::appointment.appointment', {
        sort: { createdAt: 'desc' },
        populate: {
          patient: {
            populate: ['user']
          },
          doctor: {
            populate: ['user']
          },
          requestedDoctor: {
            populate: ['user']
          },
          time_slot: true,
        }
      });

      const formatted = appointments.map(app => {
        const patient = app.patient;
        const doctor = app.doctor || app.requestedDoctor;

        const patientName = patient?.nom || patient?.user?.username || patient?.user?.email || (patient?.id ? `Patient #${patient.id}` : 'N/A');
        const doctorName = doctor?.nom || doctor?.user?.username || doctor?.speciality || (doctor?.id ? `Dr. #${doctor.id}` : 'N/A');

        return {
          id: app.id,
          appointmentStatus: app.appointmentStatus,
          appointmentDate: app.appointmentDate,
          type: app.type,
          notes: app.notes,
          patientCheckIn: app.patientCheckIn,
          patient: patient ? { id: patient.id, nom: patientName, phone: patient.phone } : null,
          doctor: doctor ? { id: doctor.id, nom: doctorName, speciality: doctor.speciality } : null,
          time_slot: app.time_slot ? { id: app.time_slot.id, startTime: app.time_slot.startTime } : null,
        };
      });

      ctx.send({ data: formatted });
    } catch (err) {
      console.error('ERROR find appointments:', err);
      ctx.throw(400, err.message);
    }
  },



  async create(ctx) {
    const { timeSlotId, DoctorId, type, notes } = ctx.request.body.data;
    const userAuthId = ctx.state.user.id;

    try {
      const appointment = await strapi.service('api::appointment.appointment').createAppointment({
        userAuthId,
        timeSlotId,
        DoctorId,
        type,
        notes
      });
      ctx.send({ data: appointment });
    } catch (err) {
      console.error("ERREUR CRÉATION RDV:", err);
      if (err.details) {
        console.error("DÉTAILS ERREUR:", JSON.stringify(err.details, null, 2));
      }
      ctx.throw(400, err.message);
    }
  },

  async update(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;
    const data = ctx.request.body.data;

    try {
      const updated = await strapi.service('api::appointment.appointment').updateAppointment(appointmentId, userAuthId, data);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async cancel(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;

    try {
      const updated = await strapi.service('api::appointment.appointment').cancelAppointment(appointmentId, userAuthId);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async myAppointments(ctx) {
    const userAuthId = ctx.state.user.id;

    try {
      const appointments = await strapi.service('api::appointment.appointment').myAppointments(userAuthId);
      ctx.send({ data: appointments });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async doctorAppointments(ctx) {
    const userAuthId = ctx.state.user.id;

    try {
      const appointments = await strapi.service('api::appointment.appointment').doctorAppointments(userAuthId);
      ctx.send({ data: appointments });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async confirm(ctx) {
    const appointmentId = ctx.params.id;
    try {
      const updated = await strapi.service('api::appointment.appointment').confirmAppointment(appointmentId);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async activate(ctx) {
    const appointmentId = ctx.params.id;
    try {
      const activated = await strapi.service('api::appointment.appointment').activateAppointment(appointmentId);
      ctx.send({ data: activated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },
}));