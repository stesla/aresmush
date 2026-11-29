module AresMUSH
  module ICCalendar
    class ICCalendarListCmd
      include CommandHandler

      def handle
        entries = ICCalendar.upcoming_entries
        template = ICCalendarListTemplate.new(entries, t('ic_calendar.upcoming_title'), enactor, ICCalendar.sorted_entries)
        client.emit template.render
      end
    end
  end
end
