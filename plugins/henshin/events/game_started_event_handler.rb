module AresMUSH
  module Henshin
    class GameStartedEventHandler
      def on_event(event)
        Henshin.install_core_patches
      end
    end
  end
end
