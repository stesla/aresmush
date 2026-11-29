module AresMUSH
  module ICCalendar
    class ICCalendarAllCmd
      include CommandHandler

      def handle
        entries = ICCalendar.sorted_entries
        template = ICCalendarListTemplate.new(entries, t('ic_calendar.all_title'), enactor, entries)
        client.emit template.render
      end
    end
  end
end
