$:.unshift File.dirname(__FILE__)

module AresMUSH
  module ActiveScenes
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      {}
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "scene"
        return nil if !defined?(Scenes::SceneStartCmd)
        case cmd.switch
        when "start"
          return SceneLimitStartCmd
        when "webstart"
          return SceneLimitWebStartCmd
        when "join"
          return SceneLimitJoinCmd
        when "restart"
          return SceneLimitRestartCmd
        end
      when "event"
        return nil if cmd.switch != "scene"
        return EventLimitSceneCmd if defined?(Events::EventCreateSceneCmd)
      end
      nil
    end

    def self.get_web_request_handler(request)
      case request.cmd
      when "createScene"
        return CreateSceneLimitHandler if defined?(Scenes::CreateSceneRequestHandler)
      when "joinScene"
        return JoinSceneLimitHandler if defined?(Scenes::JoinSceneRequestHandler)
      when "createEventScene"
        return CreateEventSceneLimitHandler if defined?(Events::CreateEventSceneRequestHandler)
      end
      nil
    end

    def self.check_config
      ActiveScenesConfigValidator.new.validate
    end
  end
end
