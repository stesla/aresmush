module AresMUSH
  module ActiveScenes
    class JoinSceneLimitHandler
      def handle(request)
        error = Website.check_login(request)
        return error if error

        scene = Scene[request.args['id']]
        if (scene)
          limit_error = ActiveScenes.check_join_scene(request.enactor, scene)
          return { error: limit_error } if limit_error
        end

        Scenes::JoinSceneRequestHandler.new.handle(request)
      end
    end
  end
end
