module AresMUSH
  module Agefreeze

    def self.is_frozen?(model)
      frozen = model.frozen_age
      !frozen.nil? && frozen > 0
    end

    def self.freeze_age(model, age)
      model.update(frozen_age: age)
    end

    def self.parse_age(value)
      return nil if value.nil?
      text = value.to_s.strip
      return nil if text.empty?
      return nil if text !~ /\A\d+\z/
      text.to_i
    end

    def self.set_age(model, age)
      birthdate = Demographics.set_random_birthdate(model, age)
      freeze_age(model, age)
      birthdate
    end

    def self.freeze_all
      count = 0

      Character.all.each do |char|
        next if is_frozen?(char)
        age = Demographics.calculate_age(char.birthdate)
        next if age.nil? || age <= 0

        freeze_age(char, age)
        count += 1
      end

      count
    end

    def self.min_age
      Global.read_config("agefreeze", "min_age") || Global.read_config("demographics", "min_age")
    end

    def self.max_age
      Global.read_config("agefreeze", "max_age") || Global.read_config("demographics", "max_age")
    end

    def self.freezeall_cron
      Global.read_config("agefreeze", "freezeall_cron") || {}
    end

    def self.freezeall_cron_enabled?
      config = freezeall_cron
      return true if !config.key?("enabled")
      enabled = config["enabled"]
      return false if enabled.nil?
      !([ false, "false", "no", "off", 0 ].include?(enabled.to_s.downcase) || enabled == false)
    end

    def self.freezeall_cron_spec
      config = freezeall_cron
      spec = {}

      [ "day", "day_of_week", "hour", "minute" ].each do |key|
        spec[key] = config[key] if config[key]
      end

      spec["hour"] = [ 3 ] if !spec["hour"]
      spec["minute"] = [ 0 ] if !spec["minute"]
      spec
    end
  end
end
