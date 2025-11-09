class GameWord < ApplicationRecord
  belongs_to :game
  belongs_to :word
  belongs_to :guessed_by_player, class_name: "Player", optional: true, foreign_key: "guessed_by_player_id"

  validates :status, inclusion: { in: %w[active guessed skipped] }

  scope :active, -> { where(status: "active") }
  scope :guessed, -> { where(status: "guessed") }

  def mark_guessed!(player)
    update!(
      status: "guessed",
      guessed_by_player_id: player.id,
      guessed_at: Time.current
    )
  end
end
