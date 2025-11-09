class Word < ApplicationRecord
  has_many :game_words, dependent: :destroy
  has_many :games, through: :game_words

  validates :text, presence: true, uniqueness: { case_sensitive: false }

  before_save :normalize_text

  scope :random_selection, ->(count) { order("RANDOM()").limit(count) }
  scope :by_category, ->(category) { where(category: category) }

  private

  def normalize_text
    self.text = text.strip.downcase if text
  end
end
