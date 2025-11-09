class Game < ApplicationRecord
  has_many :players, dependent: :destroy
  has_many :game_words, dependent: :destroy
  has_many :words, through: :game_words
  has_many :guesses, dependent: :destroy

  validates :status, presence: true, inclusion: { in: %w[waiting in_progress round_summary completed] }
  validates :room_code, presence: true, uniqueness: true
  validates :turn_duration, numericality: { greater_than: 0 }

  before_validation :generate_room_code, on: :create

  scope :active, -> { where(status: [ "waiting", "in_progress" ]) }
  scope :waiting, -> { where(status: "waiting") }

  def red_team_players
    players.where(team: "red")
  end

  def blue_team_players
    players.where(team: "blue")
  end

  def current_clue_giver
    players.find_by(is_clue_giver: true)
  end

  def active_words
    game_words.where(status: "active").includes(:word)
  end

  def time_remaining
    return 0 unless turn_started_at
    elapsed = Time.current - turn_started_at
    [ turn_duration - elapsed.to_i, 0 ].max
  end

  def turn_expired?
    time_remaining <= 0
  end

  private

  def generate_room_code
    self.room_code ||= SecureRandom.alphanumeric(6).upcase
  end
end
