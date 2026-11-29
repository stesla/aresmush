module AresMUSH
  module ActiveScenes
    class ActiveScenesConfigValidator
      attr_accessor :validator

      def initialize
        @validator = Manage::ConfigValidator.new("activescenes")
      end

      def validate
        if (!Global.read_config("activescenes"))
          return ["activescenes config file is missing."]
        end

        @validator.require_boolean('enabled')
        @validator.require_int('max_active_scenes', 1)
        @validator.require_boolean('count_alts')
        @validator.require_boolean('check_scene_creation')
        @validator.require_boolean('check_scene_joining')
        @validator.require_boolean('count_room_presence')
        @validator.require_boolean('log_blocked_attempts')
        @validator.require_list('exempt_scene_types')
        @validator.require_list('exempt_characters')
        @validator.require_text('bypass_permission')

        @validator.errors
      end
    end
  end
end
