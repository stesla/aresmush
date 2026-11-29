module AresMUSH
  module RoomTime
    def self.scene_default_ooc_date?
      value = Global.read_config("roomtime", "scene_default_ooc_date")
      value.nil? ? true : value
    end

    def self.scene_default_icdate(enactor)
      ooc_date = OOCTime.localtime(enactor, Time.now)
      "#{ic_year_display}-#{ooc_date.strftime('%m-%d')}"
    end

    def self.override_scene_start_date(response, enactor)
      return response if !response.is_a?(Hash)
      return response if response[:error] || response["error"]

      key = response.key?(:scene_start_date) ? :scene_start_date : "scene_start_date"
      response[key] = scene_default_icdate(enactor)
      response
    end

    class GameInfoRequestHandler
      def handle(request)
        response = Website::GetGameInfoRequestHandler.new.handle(request)
        RoomTime.override_scene_start_date(response, request.enactor)
      end
    end

    class SidebarInfoRequestHandler
      def handle(request)
        response = Website::GetSidebarInfoRequestHandler.new.handle(request)
        return response if !response.is_a?(Hash)
        return response if response[:error] || response["error"]

        game = response[:game] || response["game"]
        RoomTime.override_scene_start_date(game, request.enactor)
        response
      end
    end
  end
end
