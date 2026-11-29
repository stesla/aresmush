$:.unshift File.dirname(__FILE__)

module AresMUSH
  module ExitOrder
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      { "exord" => "exitorder" }
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "exitorder"
        return ExitOrderCmd
      when "exits"
        case cmd.switch
        when "order", "up", "down", "top", "bottom", "move", "reset"
          return ExitOrderCmd
        end
      end
      nil
    end

    def self.get_event_handler(event_name)
      case event_name
      when "GameStartedEvent"
        return GameStartedEventHandler
      end
      nil
    end
  end
end
