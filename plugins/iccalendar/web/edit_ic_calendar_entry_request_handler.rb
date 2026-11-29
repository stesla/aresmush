module AresMUSH
  module ICCalendar
    class EditICCalendarEntryRequestHandler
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

        title = request.args['title'].to_s.strip
        dates = ICCalendar.parse_entry_dates(request.args['start_date'], request.args['end_date'])
        return dates if dates[:error]

        if title.blank?
          return { error: t('ic_calendar.entry_required') }
        end

        category = ICCalendar.validate_category(request.args['category']) || entry.category
        description = ICCalendar.text_for_mush(Website.format_input_for_mush(request.args['description'].to_s))
        recurring = request.args.key?('repeats_annually') ?
          ICCalendar.truthy?(request.args['repeats_annually']) : entry.recurring?

        attributes = ICCalendar.entry_attributes(title, dates, category, description)
        attributes[:repeats_annually] = true if recurring || dates[:rule]

        ICCalendar.update_entry(entry, enactor, attributes)

        { id: entry.id }
      end
    end
  end
end
