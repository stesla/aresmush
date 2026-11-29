module AresMUSH
  module ExitOrder
    module RoomTemplatePatch
      def exits
        return non_foyer_exits if is_foyer
        ExitOrder.ordered_exits(@room)
      end

      def foyer_exits
        ExitOrder.ordered_exits(@room).select { |e| e.dest && e.name.is_integer? }
      end

      def non_foyer_exits
        ExitOrder.ordered_exits(@room).select { |e| !e.name.is_integer? || !e.dest }
      end
    end

    module ExitsCmdPatch
      def handle
        if self.details
          list = enactor_room.exits.map { |e| "#{e.dbref.ljust(6)} #{e.name.ljust(10)} #{e.destination_name}" }
        elsif client.screen_reader
          list = ExitOrder.ordered_exits(enactor_room).map { |e| "#{e.name} - #{e.destination_name}" }
        else
          list = ExitOrder.ordered_exits(enactor_room).map { |e| "#{Describe.format_exit_name(e)} #{e.destination_name}" }
        end
        client.emit BorderedListTemplate.new(list).render
      end
    end

    def self.apply_patches
      if defined?(AresMUSH::Describe::RoomTemplate)
        AresMUSH::Describe::RoomTemplate.prepend(RoomTemplatePatch)
      end
      if defined?(AresMUSH::Rooms::ExitsCmd)
        AresMUSH::Rooms::ExitsCmd.prepend(ExitsCmdPatch)
      end
    end
  end
end

AresMUSH::ExitOrder.apply_patches
