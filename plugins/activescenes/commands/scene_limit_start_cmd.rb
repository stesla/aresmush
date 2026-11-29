module AresMUSH
  module ActiveScenes
    class SceneLimitStartCmd
      include CommandHandler

      def handle
        error = ActiveScenes.check_new_scene(enactor, Scenes.scene_types.first, "starting a scene")
        if (error)
          client.emit_failure error
          return
        end
        Scenes::SceneStartCmd.new(client, cmd, enactor).on_command
      end
    end

    class SceneLimitWebStartCmd
      include CommandHandler

      def handle
        error = ActiveScenes.check_new_scene(enactor, Scenes.scene_types.first, "starting a web scene")
        if (error)
          client.emit_failure error
          return
        end
        Scenes::SceneWebStartCmd.new(client, cmd, enactor).on_command
      end
    end
  end
end
