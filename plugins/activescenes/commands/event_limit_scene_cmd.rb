module AresMUSH
  module ActiveScenes
    class EventLimitSceneCmd
      include CommandHandler

      def handle
        error = ActiveScenes.check_new_scene(enactor, Scenes.scene_types.first, "starting an event scene")
        if (error)
          client.emit_failure error
          return
        end
        Events::EventCreateSceneCmd.new(client, cmd, enactor).on_command
      end
    end
  end
end
