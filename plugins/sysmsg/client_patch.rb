module AresMUSH
  module Sysmsg

    module ClientPatch
      def emit_ooc(msg)
        return super if self.screen_reader
        Sysmsg.message(self, :ooc, msg)
      end

      def emit_success(msg)
        return super if self.screen_reader
        Sysmsg.message(self, :success, msg)
      end

      def emit_failure(msg)
        return super if self.screen_reader
        Sysmsg.message(self, :failure, msg)
      end
    end
  end
end

if defined?(AresMUSH::Client)
  AresMUSH::Client.prepend(AresMUSH::Sysmsg::ClientPatch)
end
