class Player < ApplicationRecord
  belongs_to :game
  has_many :guesses, dependent: :destroy

  validates :name, presence: true
  validates :session_id, presence: true
  validates :team, inclusion: { in: %w[red blue], allow_nil: true }
  validates :session_id, uniqueness: { scope: :game_id }

  scope :on_team, ->(team) { where(team: team) }
  scope :red_team, -> { where(team: "red") }
  scope :blue_team, -> { where(team: "blue") }

  def can_guess?
    team.present? && !is_clue_giver && game.status == "in_progress"
  end

  def teammate?(other_player)
    team == other_player.team
  end
end
