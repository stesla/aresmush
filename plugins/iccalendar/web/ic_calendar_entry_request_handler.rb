module AresMUSH
  module ICCalendar
    class ICCalendarEntryRequestHandler
      def handle(request)
        error = Website.check_login(request, true)
        return error if error

        entry = ICCalendarEntry[request.args['entry_id'].to_i]
        if !entry
          return { error: t('ic_calendar.entry_not_found') }
        end

        { entry: ICCalendar.web_data(entry) }
      rescue StandardError => e
        Global.logger.error "Error reading IC calendar entry: #{e}"
        { error: t('webportal.unexpected_error') }
      end
    end
  end
end
