$:.unshift File.dirname(__FILE__)

module AresMUSH
  module Agefreeze
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("agefreeze", "shortcuts") || {}
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "agefreeze"
        case cmd.switch
        when "set"
          SetAgeCmd
        when "freezeall"
          FreezeAllCmd
        end
      when "age"
        AgeCmd
      when "demographic"
        AgeCmd if cmd.switch_is?("set") && cmd.args.to_s =~ /\Aage\s*=/i
      end
    end

    def self.get_event_handler(event_name)
      return FreezeAllCronHandler if event_name == "CronEvent"
      nil
    end

    def self.get_web_request_handler(request)
      return ChargenCharRequestHandler if request.cmd == "chargenChar"
      nil
    end

    def self.plugin_version
      ""
    end
  end
end
