module AresMUSH
  module Agefreeze
    class ChargenCharRequestHandler

      def handle(request)
        response = AresMUSH::Chargen::ChargenCharRequestHandler.new.handle(request)
        return response if !response.is_a?(Hash)
        return response if response[:error] || response[:chargen_locked]

        char = Character.find_one_by_name(request.args['id'])
        return response if !char

        age_field = response[:demographics] ? response[:demographics]['age'] : nil
        age = char.age.to_i

        if (age_field)
          age_field[:value] = age > 0 ? age.to_s : ""
        end

        response[:age] = age
        response
      end
    end
  end
end
