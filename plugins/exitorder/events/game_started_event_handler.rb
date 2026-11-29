module AresMUSH
  module ExitOrder
    class GameStartedEventHandler
      def on_event(event)
        ExitOrder.apply_patches
      end
    end
  end
end
