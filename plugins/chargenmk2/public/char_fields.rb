module AresMUSH
  class Character
    attribute :daily_footprint if !method_defined?(:daily_footprint)
    attribute :civilian_life if !method_defined?(:civilian_life)
    attribute :magical_kit if !method_defined?(:magical_kit)
    attribute :ooc_notes if !method_defined?(:ooc_notes)
  end
end
