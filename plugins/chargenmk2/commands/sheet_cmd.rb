module AresMUSH
  module Chargenmk2
    class SheetCmd
      include CommandHandler

      attr_accessor :target

      def parse_args
        self.target = cmd.args ? titlecase_arg(cmd.args) : enactor_name
      end

      def required_args
        [ self.target ]
      end

      def handle
        ClassTargetFinder.with_a_character(self.target, client, enactor) do |model|
          template = BorderedDisplayTemplate.new(Chargenmk2.sheet_text(model),
            t('chargenmk2.sheet_title', :name => model.name))
          client.emit template.render
        end
      end
    end
  end
end
