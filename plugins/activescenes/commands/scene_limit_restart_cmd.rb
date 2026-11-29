module AresMUSH
  module ActiveScenes
    class SceneLimitRestartCmd
      include CommandHandler

      def handle
        scene = cmd.args ? Scene[cmd.args.to_i] : nil
        if (scene && scene.completed)
          error = ActiveScenes.check_new_scene(enactor, scene.scene_type, "restarting a scene")
          if (error)
            client.emit_failure error
            return
          end
        end
        Scenes::SceneRestartCmd.new(client, cmd, enactor).on_command
      end
    end
  end
end
