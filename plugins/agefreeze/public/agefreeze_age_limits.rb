module AresMUSH
  module Demographics
    module AgefreezeLimits

      def check_age(age)
        min = Agefreeze.min_age
        max = Agefreeze.max_age
        return super if min.nil? || max.nil?
        return nil if age.nil?

        if age < min || age > max
          return t('demographics.age_outside_limits', :min => min, :max => max)
        end

        nil
      end
    end
  end
end

AresMUSH::Demographics.singleton_class.prepend(AresMUSH::Demographics::AgefreezeLimits)
