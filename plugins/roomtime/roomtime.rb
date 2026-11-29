$:.unshift File.dirname(__FILE__)

module AresMUSH
  module RoomTime
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("roomtime", "shortcuts") || {}
    end

    def self.get_cmd_handler(client, cmd, enactor)
      return nil if cmd.root != "roomtime"

      case cmd.switch
      when nil, "ic", "ooc"
        RoomTimeCmd
      else
        nil
      end
    end

    def self.get_web_request_handler(request)
      return nil if !RoomTime.scene_default_ooc_date?

      case request.cmd.to_s
      when "game"
        return nil if !defined?(Website::GetGameInfoRequestHandler)
        RoomTime::GameInfoRequestHandler
      when "sidebarInfo"
        return nil if !defined?(Website::GetSidebarInfoRequestHandler)
        RoomTime::SidebarInfoRequestHandler
      end
    end

    def self.plugin_version
      ""
    end
  end
end
