module AresMUSH
  module Oocsearch
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.get_web_request_handler(request)
      case request.cmd
      when "searchScenes"
        return SearchScenesRequestHandler
      end
      nil
    end
  end
end
