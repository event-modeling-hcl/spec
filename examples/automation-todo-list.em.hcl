# An automation with a to-do list. View form scenarios (v0.6.0) state when an
# appointment enters the list and when the completion event removes it.

board {
  workflows = [
    workflow.request_appointment_reminder,
  ]
}

bounded_context "appointments" {
  title = "Appointments"

  field_type "appointment_id" {
    type         = "UUID"
    id_attribute = true
  }

  event "appointment_added" {
    title  = "Appointment Added"
    fields = [field_type.appointment_id]
  }

  event "appointment_reminder_requested" {
    title  = "Appointment Reminder Requested"
    fields = [field_type.appointment_id]
  }
}

automation "request_appointment_reminder" {
  title = "Request Appointment Reminder"

  readmodel "appointments_needing_reminder" {
    title    = "Appointments Needing Reminder"
    question = "Which added appointments still need a reminder?"
    fields   = [field_type.appointments.appointment_id]
    from = [
      event.appointments.appointment_added,
      event.appointments.appointment_reminder_requested,
    ]
    to = [processor.reminder_processor]
  }

  processor "reminder_processor" {
    title = "Reminder Processor"
    to    = [command.request_reminder]
  }

  command "request_reminder" {
    title  = "Request Reminder"
    fields = [field_type.appointments.appointment_id]
    to     = [event.appointments.appointment_reminder_requested]
  }

  scenario "reminder_is_requested" {
    title = "Reminder Is Requested"

    given {
      readmodel = readmodel.appointments_needing_reminder
    }

    when {
      processor = processor.reminder_processor
    }

    then {
      event = event.appointments.appointment_reminder_requested
    }
  }

  scenario "added_appointment_needs_reminder" {
    title = "Added Appointment Needs Reminder"

    given {
      event = event.appointments.appointment_added
    }

    then {
      readmodel = readmodel.appointments_needing_reminder
    }
  }

  scenario "reminded_appointment_leaves_the_list" {
    title = "Reminded Appointment Leaves The List"

    given {
      event = event.appointments.appointment_added
    }

    given {
      event = event.appointments.appointment_reminder_requested
    }

    then {
      expect_empty_list = true
      readmodel         = readmodel.appointments_needing_reminder
    }
  }
}
