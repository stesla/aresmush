module AresMUSH
  module ActiveScenes
    class SceneLimitJoinCmd
      include CommandHandler

      def handle
        scene = cmd.args ? Scene[cmd.args.to_i] : nil
        if (scene)
          error = ActiveScenes.check_join_scene(enactor, scene)
          if (error)
            client.emit_failure error
            return
          end
        end
        Scenes::SceneJoinCmd.new(client, cmd, enactor).on_command
      end
    end
  end
end
