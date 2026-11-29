module AresMUSH
  module ICCalendar
    class ICCalendarDeleteCmd
      include CommandHandler

      attr_accessor :num

      def parse_args
        self.num = integer_arg(cmd.args)
      end

      def required_args
        [ self.num ]
      end

      def check_can_manage
        return t('ic_calendar.no_permission') if !ICCalendar.can_manage?(enactor)
        nil
      end

      def handle
        ICCalendar.with_an_entry(self.num, client) do |entry|
          ICCalendar.delete_entry(entry, enactor)
          client.emit_success t('ic_calendar.entry_deleted', :title => entry.title)
        end
      end
    end
  end
end
