module AresMUSH
  module RoomTime
    def self.freeze_ic_clock?
      value = Global.read_config("roomtime", "freeze_ic_clock")
      value.nil? ? true : value
    end

    def self.frozen_ic_date_tracks_ooc?
      value = Global.read_config("roomtime", "frozen_ic_date_tracks_ooc")
      value.nil? ? true : value
    end

    def self.frozen_ic_time
      raw = Global.read_config("roomtime", "frozen_ic_time").to_s.strip
      raw = "2020-01-01 12:00" if raw.empty?

      if @frozen_ic_time_raw != raw
        @frozen_ic_time_raw = raw
        begin
          @frozen_ic_time = DateTime.strptime(raw, "%Y-%m-%d %H:%M")
        rescue ArgumentError
          Global.logger.warn "Invalid roomtime:frozen_ic_time '#{raw}'. Using 2020-01-01 12:00."
          @frozen_ic_time = DateTime.new(2020, 1, 1, 12, 0, 0)
        end
      end
      @frozen_ic_time
    end

    def self.ooc_today
      DateTime.now
    end

    def self.current_ic_time
      base = frozen_ic_time
      return base if !frozen_ic_date_tracks_ooc?

      today = ooc_today
      year = base.year
      if today.month == 2 && today.day == 29 && !Date.leap?(year)
        year = 2020
      end

      DateTime.new(year, today.month, today.day, base.hour, base.min, base.sec, base.offset)
    rescue ArgumentError
      base
    end

    def self.ic_year_display
      display = Global.read_config("roomtime", "ic_year_display")
      display.to_s.strip.empty? ? "202X" : display.to_s
    end

    def self.apply_ic_year(format)
      display = self.ic_year_display
      format.gsub(/%[Yy]/) { display }
    end

    def self.current_ic_time?(time)
      self.freeze_ic_clock? && time == self.current_ic_time
    end

    def self.ic_date_only_format(format)
      time_token = /%(?:[EO])?[HkIlMSLNTpPZTrRX]/
      separator = /[\s,;:().\/\[\]\-|]*/
      result = format.to_s
      result = result.sub(/\A#{separator}(?:#{time_token}#{separator})+#{separator}(?:(?:on|at)\s+)?/i, "")
      result = result.sub(/#{separator}(?:(?:on|at)\s+)?(?:#{time_token}#{separator})+#{separator}\z/i, "")
      result.strip
    end

    module ICTimeClockExtensions
      def ictime
        return super if !RoomTime.freeze_ic_clock?
        RoomTime.current_ic_time
      end

      def ic_short_timestr(time)
        return super if !RoomTime.current_ic_time?(time)
        format = Global.read_config("datetime", "short_date_format")
        format = ICTime.substitute_ic_names(format, time)
        l(time, format: RoomTime.apply_ic_year(format))
      end

      def ic_long_timestr(time)
        format = Global.read_config("datetime", "long_date_format")
        format = RoomTime.ic_date_only_format(format)
        format = ICTime.substitute_ic_names(format, time)
        format = RoomTime.apply_ic_year(format) if RoomTime.current_ic_time?(time)
        l(time, format: format)
      end
    end
  end
end

module AresMUSH
  module ICTime
    singleton_class.prepend(RoomTime::ICTimeClockExtensions)
  end
end
