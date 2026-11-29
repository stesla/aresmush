module AresMUSH
  module ICCalendar
    class DeleteICCalendarEntryRequestHandler
      def handle(request)
        entry = ICCalendarEntry[request.args['entry_id'].to_i]
        if !entry
          return { error: t('ic_calendar.entry_not_found') }
        end

        enactor = request.enactor

        error = Website.check_login(request)
        return error if error

        request.log_request

        if !ICCalendar.can_manage?(enactor)
          return { error: t('ic_calendar.no_permission') }
        end

        ICCalendar.delete_entry(entry, enactor)
        {}
      end
    end
  end
end
