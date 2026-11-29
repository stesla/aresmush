module AresMUSH
  module Chargenmk2

    module FieldView
      attr_accessor :target

      def parse_args
        self.target = cmd.args ? titlecase_arg(cmd.args) : enactor_name
      end

      def required_args
        [ self.target ]
      end

      def handle
        key = field_key
        ClassTargetFinder.with_a_character(self.target, client, enactor) do |model|
          text = model.send(key).blank? ? t('chargenmk2.not_set') : MarkdownFormatter.new.to_mush(model.send(key))
          template = BorderedDisplayTemplate.new text, "#{Chargenmk2.field_title(key)} - #{model.name}"
          client.emit template.render
        end
      end
    end

    module FieldEdit
      attr_accessor :target

      def parse_args
        self.target = cmd.args ? trim_arg(cmd.args) : enactor_name
      end

      def handle
        key = field_key
        ClassTargetFinder.with_a_character(self.target, client, enactor) do |model|
          error = Chargenmk2.check_chargen_locked(enactor, model)
          if (error)
            client.emit_failure error
            return
          end

          current = model.send(key) || ""
          if (self.target == enactor_name)
            Utils.grab client, enactor, "#{command_root}/set #{current}"
          else
            Utils.grab client, enactor, "#{command_root}/set #{self.target}=#{current}"
          end
        end
      end
    end

    module FieldSet
      attr_accessor :target, :value

      def parse_args
        args = cmd.args || ""

        if (Chargenmk2.can_manage?(enactor) && args =~ /^\S+\=/)
          self.target = args.before("=")
          self.value = args.after("=")
        else
          self.target = enactor_name
          self.value = args
        end
      end

      def required_args
        [ self.target ]
      end

      def handle
        key = field_key
        ClassTargetFinder.with_a_character(self.target, client, enactor) do |model|
          error = Chargenmk2.check_chargen_locked(enactor, model)
          if (error)
            client.emit_failure error
            return
          end

          error = Chargenmk2.check_length(self.value)
          if (error)
            client.emit_failure error
            return
          end

          value = self.value.blank? ? nil : self.value
          model.update(key => value)

          title = Chargenmk2.field_title(key)
          if (value)
            client.emit_success t('chargenmk2.field_set', :field => title)
          else
            client.emit_success t('chargenmk2.field_cleared', :field => title)
          end
        end
      end
    end

    class DailyFootprintCmd
      include CommandHandler
      include FieldView

      def field_key
        :daily_footprint
      end

      def command_root
        "footprint"
      end
    end

    class DailyFootprintEditCmd
      include CommandHandler
      include FieldEdit

      def field_key
        :daily_footprint
      end

      def command_root
        "footprint"
      end
    end

    class DailyFootprintSetCmd
      include CommandHandler
      include FieldSet

      def field_key
        :daily_footprint
      end

      def command_root
        "footprint"
      end
    end

    class CivilianLifeCmd
      include CommandHandler
      include FieldView

      def field_key
        :civilian_life
      end

      def command_root
        "civlife"
      end
    end

    class CivilianLifeEditCmd
      include CommandHandler
      include FieldEdit

      def field_key
        :civilian_life
      end

      def command_root
        "civlife"
      end
    end

    class CivilianLifeSetCmd
      include CommandHandler
      include FieldSet

      def field_key
        :civilian_life
      end

      def command_root
        "civlife"
      end
    end

    class MagicalKitCmd
      include CommandHandler
      include FieldView

      def field_key
        :magical_kit
      end

      def command_root
        "magickit"
      end
    end

    class MagicalKitEditCmd
      include CommandHandler
      include FieldEdit

      def field_key
        :magical_kit
      end

      def command_root
        "magickit"
      end
    end

    class MagicalKitSetCmd
      include CommandHandler
      include FieldSet

      def field_key
        :magical_kit
      end

      def command_root
        "magickit"
      end
    end

    class OocNotesCmd
      include CommandHandler
      include FieldView

      def field_key
        :ooc_notes
      end

      def command_root
        "oocnotes"
      end
    end

    class OocNotesEditCmd
      include CommandHandler
      include FieldEdit

      def field_key
        :ooc_notes
      end

      def command_root
        "oocnotes"
      end
    end

    class OocNotesSetCmd
      include CommandHandler
      include FieldSet

      def field_key
        :ooc_notes
      end

      def command_root
        "oocnotes"
      end
    end
  end
end
