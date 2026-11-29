module AresMUSH
  module RoomTime
    class RoomTimeCmd
      include CommandHandler

      def check_can_manage
        return nil if !cmd.switch
        return t('dispatcher.not_allowed') if !RoomTime.can_manage?(enactor, enactor_room)
        return nil
      end

      def handle
        case cmd.switch
        when "ic"
          toggle_ic
        when "ooc"
          toggle_ooc
        else
          show_status
        end
      end

      def toggle_ic
        room = enactor_room
        room.update(room_hide_ic_time: !room.room_hide_ic_time)
        if room.show_ic_time?
          client.emit_ooc t('roomtime.ic_on')
        else
          client.emit_ooc t('roomtime.ic_off')
        end
      end

      def toggle_ooc
        room = enactor_room
        room.update(room_hide_ooc_time: !room.room_hide_ooc_time)
        if room.show_ooc_time?
          client.emit_ooc t('roomtime.ooc_on')
        else
          client.emit_ooc t('roomtime.ooc_off')
        end
      end

      def show_status
        room = enactor_room
        client.emit_ooc t('roomtime.title', :room => room.name_and_area)
        client.emit_ooc t('roomtime.ic_status', :status => status_word(room.show_ic_time?))
        client.emit_ooc t('roomtime.ooc_status', :status => status_word(room.show_ooc_time?))
        client.emit_ooc t('roomtime.help_hint')
      end

      def status_word(shown)
        shown ? t('roomtime.shown') : t('roomtime.hidden')
      end
    end
  end
end
