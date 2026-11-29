$:.unshift File.dirname(__FILE__)

module AresMUSH
  module SceneCheck
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.shortcuts
      Global.read_config("scenecheck", "shortcuts") || {}
    end

    def self.get_cmd_handler(client, cmd, enactor)
      return SceneCheckCmd if cmd.root.downcase == "scenecheck"
      nil
    end

    def self.get_web_request_handler(request)
      return SceneActivityRequestHandler if request.cmd == "sceneActivity"
      nil
    end
  end
end
