module AresMUSH
  module SceneCheck
    class SceneCheckTemplate < ErbTemplateRenderer
      attr_accessor :entries, :days

      def initialize(entries, days, enactor)
        @entries = entries
        @days = days
        @enactor = enactor
        super File.dirname(__FILE__) + "/scene_check.erb"
      end

      def name(entry)
        entry[:char].name
      end

      def last_scene(entry)
        if entry[:last_completed]
          OOCTime.local_short_timestr(@enactor, entry[:last_completed])
        else
          t('scenecheck.never')
        end
      end

      def days_since(entry)
        entry[:days_since] ? entry[:days_since] : t('scenecheck.never')
      end
    end
  end
end
