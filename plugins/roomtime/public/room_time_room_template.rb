module AresMUSH
  module RoomTime
    module RoomTemplateExtensions
      def render
        output = super

        clock = "#{ooc_time} ~ #{ic_time}"
        clock_line = "#{clock}\n"
        return output if !output.include?(clock_line)
        return output if @room.show_ic_time? && @room.show_ooc_time?

        visible = []
        visible << ooc_time if @room.show_ooc_time?
        visible << ic_time if @room.show_ic_time?

        replacement = visible.join(" ~ ")
        replacement = "#{replacement}\n" if !replacement.empty?
        output.sub(clock_line) { replacement }
      end
    end
  end
end

module AresMUSH
  module Describe
    class RoomTemplate
      prepend RoomTime::RoomTemplateExtensions
    end
  end
end
