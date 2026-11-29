module AresMUSH
  module Agefreeze

    class AgeCmd
      include CommandHandler

      attr_accessor :name, :age, :is_self

      def parse_args
        self.name = enactor_name
        self.age = nil
        self.is_self = true

        if cmd.root == "demographic"
          args = cmd.parse_args(ArgParser.arg1_equals_optional_arg2)
          value = args.arg2.to_s

          if value.include?("=")
            target, number = value.split("=", 2)
            self.name = titlecase_arg(target)
            self.age = Agefreeze.parse_age(number)
            self.is_self = false
          else
            self.age = Agefreeze.parse_age(value)
          end
        elsif cmd.args.to_s.include?("=")
          args = cmd.parse_args(ArgParser.arg1_equals_arg2)
          self.name = titlecase_arg(args.arg1)
          self.age = Agefreeze.parse_age(args.arg2)
          self.is_self = false
        else
          self.age = Agefreeze.parse_age(cmd.args)
        end
      end

      def required_args
        [ self.name ]
      end

      def check_valid_age
        return t('demographics.invalid_age') if !self.age
        Demographics.check_age(self.age)
      end

      def check_can_manage
        return nil if self.is_self
        return t('dispatcher.not_allowed') if !Demographics.can_set_demographics?(enactor)
        nil
      end

      def check_chargen_locked
        return nil if !self.is_self
        return nil if Chargen.can_manage_apps?(enactor)
        enabled_after_cg = Global.read_config("demographics", "editable_properties")
        return nil if enabled_after_cg.include?('birthdate')
        Chargen.check_chargen_locked(enactor)
      end

      def handle
        ClassTargetFinder.with_a_character(self.name, client, enactor) do |model|
          Agefreeze.set_age(model, self.age)

          if self.is_self
            client.emit_success t('agefreeze.age_set_self', :age => self.age)
          else
            client.emit_success t('agefreeze.age_set', :name => model.name, :age => self.age)
          end
        end
      end
    end

  end
end
