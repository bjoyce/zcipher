class Guess < ApplicationRecord
  belongs_to :game
  belongs_to :player

  validates :text, presence: true
  validates :round, presence: true, numericality: { greater_than: 0 }

  before_save :normalize_text

  scope :correct, -> { where(correct: true) }
  scope :incorrect, -> { where(correct: false) }
  scope :recent, -> { order(created_at: :desc) }
  scope :for_round, ->(round) { where(round: round) }

  private

  def normalize_text
    self.text = text.strip.downcase if text
  end
end
