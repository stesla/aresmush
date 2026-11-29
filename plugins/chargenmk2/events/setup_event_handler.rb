module AresMUSH
  module Chargenmk2
    class SetupEventHandler
      def on_event(event)
        Chargenmk2.install_hooks
      end
    end
  end
end
