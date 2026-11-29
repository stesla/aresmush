$:.unshift File.dirname(__FILE__)

module AresMUSH
  module Chargenmk2

    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.get_cmd_handler(client, cmd, enactor)
      case cmd.root
      when "footprint", "footprints"
        field_handler(cmd, DailyFootprintCmd, DailyFootprintSetCmd, DailyFootprintEditCmd)
      when "civlife", "civiclife"
        field_handler(cmd, CivilianLifeCmd, CivilianLifeSetCmd, CivilianLifeEditCmd)
      when "magickit", "magicalkit"
        field_handler(cmd, MagicalKitCmd, MagicalKitSetCmd, MagicalKitEditCmd)
      when "oocnotes", "oocnote"
        field_handler(cmd, OocNotesCmd, OocNotesSetCmd, OocNotesEditCmd)
      when "sheet"
        SheetCmd
      end
    end

    def self.field_handler(cmd, view_class, set_class, edit_class)
      case cmd.switch
      when "set"
        set_class
      when "edit"
        edit_class
      else
        view_class
      end
    end

    def self.get_event_handler(event_name)
      case event_name
      when "GameStartedEvent", "ConfigUpdatedEvent"
        return SetupEventHandler
      end

      nil
    end

    def self.check_config
      config = Global.read_config("chargenmk2") || {}
      errors = []

      max_length = config['max_length']
      if (max_length && (!max_length.is_a?(Integer) || max_length < 0))
        errors << "chargenmk2: max_length must be a positive whole number."
      end

      Chargenmk2.field_keys.each do |key|
        value = config["#{key}_blurb"]
        if (value && !value.is_a?(String))
          errors << "chargenmk2: #{key}_blurb must be text."
        end
      end

      hide_misc = config['hide_chargen_misc_tab']
      if (hide_misc && hide_misc != true && hide_misc != false)
        errors << "chargenmk2: hide_chargen_misc_tab must be true or false."
      end

      lock_after = config['lock_after_approval']
      if (lock_after && lock_after != true && lock_after != false)
        errors << "chargenmk2: lock_after_approval must be true or false."
      end

      errors
    end
  end
end
