module AresMUSH
  module Oocsearch
    def self.ooc_date_matches?(scene, enactor, search_term)
      return false if !scene.created_at

      term = search_term.downcase
      display_date = OOCTime.local_short_timestr(enactor, scene.created_at)
      iso_date = OOCTime.localtime(enactor, scene.created_at).strftime("%Y-%m-%d")

      display_date.downcase.start_with?(term) || iso_date.start_with?(term)
    end
  end
end
