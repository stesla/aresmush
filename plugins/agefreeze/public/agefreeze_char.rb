module AresMUSH
  class Character
    attribute :frozen_age, :type => DataType::Integer
  end

  module Agefreeze
    module FrozenAge

      def age
        frozen = self.frozen_age
        return frozen if frozen && frozen > 0
        super
      end

      def update_demographic(key, value)
        result = super
        if key.to_s.downcase == "birthdate" && self.birthdate
          Agefreeze.freeze_age(self, Demographics.calculate_age(self.birthdate))
        end
        result
      end
    end
  end
end

AresMUSH::Character.prepend(AresMUSH::Agefreeze::FrozenAge)
