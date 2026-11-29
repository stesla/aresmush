module AresMUSH
  module ActiveScenes
    class CreateSceneLimitHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error

        completed = (request.args['completed'] || "").to_bool
        if (!completed)
          scene_type = request.args['scene_type'] || Scenes.scene_types.first
          limit_error = ActiveScenes.check_new_scene(request.enactor, scene_type, "creating a scene on the web portal")
          return { error: limit_error } if limit_error
        end

        Scenes::CreateSceneRequestHandler.new.handle(request)
      end
    end
  end
end
