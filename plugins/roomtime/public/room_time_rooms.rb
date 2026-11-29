module AresMUSH
  class Room
    attribute :room_hide_ic_time, :type => DataType::Boolean
    attribute :room_hide_ooc_time, :type => DataType::Boolean

    def show_ic_time?
      !self.room_hide_ic_time
    end

    def show_ooc_time?
      !self.room_hide_ooc_time
    end
  end
end
