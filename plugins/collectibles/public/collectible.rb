module AresMUSH
  class Collectible < Ohm::Model
    include ObjectModel

    attribute :name
    attribute :name_upcase
    attribute :description

    reference :holder, "AresMUSH::Character"

    index :name_upcase

    before_save :save_upcase

    def self.find_by_name(name)
      return nil if name.blank?
      find(name_upcase: name.strip.upcase).first
    end

    def self.sorted
      all.to_a.sort_by { |item| item.name.to_s.downcase }
    end

    def held_by?(char)
      return false if !char || self.holder_id.blank?
      self.holder_id.to_s == char.id.to_s
    end

    def save_upcase
      self.name_upcase = self.name ? self.name.strip.upcase : nil
    end
  end
end
