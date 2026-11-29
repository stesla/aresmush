module AresMUSH
  module RoomTime
    def self.can_manage?(char, room)
      return false if !char || !room
      return true if Rooms.can_build?(char)
      return Describe.can_describe?(char, room)
    end
  end
end
