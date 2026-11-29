module AresMUSH
  module Sysmsg

    def self.default_marker
      "%%"
    end

    def self.color_for(type)
      case type
      when :success
        "%xg"
      when :failure
        "%xr"
      else
        "%xc"
      end
    end

    def self.marker
      value = Global.read_config("sysmsg", "marker")
      return self.default_marker if value.nil?
      value.to_s
    end

    def self.marker_on?
      !self.marker.strip.empty?
    end

    def self.format(type, msg)
      prefix = self.marker_on? ? "#{self.marker} " : ""
      "#{self.color_for(type)}#{prefix}#{msg}%xn"
    end

    def self.message(client, type, msg)
      client.emit self.format(type, msg)
    end
  end
end
