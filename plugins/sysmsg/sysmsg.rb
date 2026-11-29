$:.unshift File.dirname(__FILE__)

module AresMUSH
  module Sysmsg
    def self.plugin_dir
      File.dirname(__FILE__)
    end

    def self.check_config
      validator = SysmsgConfigValidator.new
      validator.validate
    end
  end
end
