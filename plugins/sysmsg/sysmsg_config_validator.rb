module AresMUSH
  module Sysmsg
    class SysmsgConfigValidator
      attr_accessor :validator

      def initialize
        @validator = Manage::ConfigValidator.new("sysmsg")
      end

      def validate
        if (!@validator.config)
          @validator.errors << "sysmsg config section is missing.  Did you copy the plugin's sysmsg.yml into your game's config folder?"
          return @validator.errors
        end

        marker = Global.read_config("sysmsg", "marker")

        if (marker && !marker.kind_of?(String))
          @validator.errors << "sysmsg:marker must be a text string.  Leave it blank to turn the marker off."
        end

        @validator.errors
      end
    end
  end
end
