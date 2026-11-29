module AresMUSH
  module Henshin


    def self.active_form_name(char)
      form = active_form(char)
      form ? form['name'] : nil
    end

    def self.has_active_form?(char)
      !active_form(char).nil?
    end

    def self.switch_form(char, name)
      activate(char, name)
    end

    def self.revert_to_true_form(char)
      deactivate(char)
    end
  end
end
