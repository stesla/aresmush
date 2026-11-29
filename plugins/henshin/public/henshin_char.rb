module AresMUSH
  class Character
    attribute :henshin_forms, :type => DataType::Hash, :default => {}

    attribute :henshin_active

    attribute :henshin_true_color

    attribute :henshin_base_shortdesc
    attribute :henshin_base_desc
  end
end
