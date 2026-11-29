module AresMUSH
  module Agefreeze
    class SetAgeCmd
      include CommandHandler

      attr_accessor :name, :age

      def parse_args
        args = cmd.parse_args(ArgParser.arg1_equals_arg2)

        self.name = titlecase_arg(args.arg1)
        self.age = integer_arg(args.arg2)
      end

      def required_args
        [ self.name, self.age ]
      end

      def check_can_manage
        return t('dispatcher.not_allowed') if !Demographics.can_set_demographics?(enactor)
        return nil
      end

      def handle
        error = Demographics.check_age(self.age)
        if (error)
          client.emit_failure error
          return
        end

        ClassTargetFinder.with_a_character(self.name, client, enactor) do |model|
          Agefreeze.set_age(model, self.age)
          client.emit_success t('agefreeze.age_set', :name => model.name, :age => self.age)
        end
      end
    end
  end
end
