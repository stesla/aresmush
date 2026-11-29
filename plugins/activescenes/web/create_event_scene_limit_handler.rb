module AresMUSH
  module ActiveScenes
    class CreateEventSceneLimitHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error

        limit_error = ActiveScenes.check_new_scene(request.enactor, Scenes.scene_types.first, "creating an event scene on the web portal")
        return { error: limit_error } if limit_error

        Events::CreateEventSceneRequestHandler.new.handle(request)
      end
    end
  end
end
