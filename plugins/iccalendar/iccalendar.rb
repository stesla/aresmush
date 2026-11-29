$:.unshift File.dirname(__FILE__)

module AresMUSH
  module ICCalendar
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("ic_calendar", "shortcuts")
    end

    def self.get_cmd_handler(client, cmd, enactor)
      return nil if cmd.root != "calendar"

      switch = cmd.switch.to_s.strip
      args = cmd.args.to_s.strip

      return ICCalendarEntryCmd if switch =~ /\A\d+\z/
      return ICCalendarEntryCmd if switch.empty? && args =~ /\A\/?\d+\z/

      case switch.downcase
      when ""
        ICCalendarListCmd
      when "all"
        ICCalendarAllCmd
      when "add", "create", "new", "annual", "yearly", "rule", "vague", "floating"
        ICCalendarAddCmd
      when "edit", "update"
        ICCalendarEditCmd
      when "delete", "remove"
        ICCalendarDeleteCmd
      end
    end

    def self.get_web_request_handler(request)
      case request.cmd
      when "icCalendar"
        ICCalendarRequestHandler
      when "icCalendarEntry"
        ICCalendarEntryRequestHandler
      when "createICCalendarEntry"
        CreateICCalendarEntryRequestHandler
      when "editICCalendarEntry"
        EditICCalendarEntryRequestHandler
      when "deleteICCalendarEntry"
        DeleteICCalendarEntryRequestHandler
      end
    end
  end
end
