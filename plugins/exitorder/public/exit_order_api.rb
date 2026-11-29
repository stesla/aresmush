module AresMUSH
  module ExitOrder
    def self.can_order?(char, room)
      return false if !char || !room
      return Rooms.can_build?(char) || room.owned_by?(char)
    end

    def self.ordered_exits(room)
      exits = room.exits.to_a
      saved_ids = (room.exit_order || []).map { |id| id.to_s }
      by_id = {}
      exits.each { |e| by_id[e.id.to_s] = e }

      ordered = saved_ids.map { |id| by_id.delete(id) }.compact
      remaining = exits.select { |e| by_id.key?(e.id.to_s) }
      ordered + remaining.sort_by { |e| [e.name.to_s.downcase, e.id.to_s] }
    end

    def self.save_order(room, exits)
      room.update(exit_order: exits.map { |e| e.id.to_s })
    end
  end
end
