class GameService
  attr_reader :game

  def initialize(game)
    @game = game
  end

  def start_game
    # Set game to in_progress
    game.update!(
      status: "in_progress",
      current_round: 1,
      current_team: "red"
    )

    # Start first turn
    start_turn
  end

  def start_turn
    # Select clue giver from current team
    select_clue_giver

    # Assign random words for this turn
    assign_words

    # Start the timer
    game.update!(turn_started_at: Time.current)
  end

  def end_turn
    # Clear clue giver
    game.players.update_all(is_clue_giver: false)

    # Mark any remaining active words as skipped
    game.game_words.where(status: "active").update_all(status: "skipped")

    # Set game to showing summary
    game.update!(status: "round_summary")
  end

  def get_turn_summary
    guessed_words = game.game_words.includes(:word, :guessed_by_player).where(status: "guessed")
    skipped_words = game.game_words.includes(:word).where(status: "skipped")

    {
      guessed: guessed_words.map do |gw|
        {
          word: gw.word.text,
          player_name: gw.guessed_by_player&.name,
          guessed_at: gw.guessed_at
        }
      end,
      skipped: skipped_words.map { |gw| gw.word.text },
      team: game.current_team,
      red_score: game.red_score,
      blue_score: game.blue_score
    }
  end

  def start_next_turn
    # Switch teams
    switch_team

    # Increment round if we're back to red team
    game.increment!(:current_round) if game.current_team == "red"

    # Set game back to in_progress
    game.update!(status: "in_progress")

    # Start next turn
    start_turn
  end

  def end_turn_and_start_next
    end_turn
    start_next_turn
  end

  def check_turn_completion
    # Check if time has expired
    if game.turn_expired?
      end_turn_and_start_next
      return true
    end

    # Check if all words have been guessed
    if game.active_words.empty?
      end_turn_and_start_next
      return true
    end

    false
  end

  private

  def select_clue_giver
    # Get current team players
    team_players = game.players.where(team: game.current_team)

    # Clear all clue givers first
    game.players.update_all(is_clue_giver: false)

    # Select random player from current team
    clue_giver = team_players.sample
    clue_giver&.update!(is_clue_giver: true)
  end

  def assign_words(count = 10)
    # Remove existing game words for this turn
    game.game_words.destroy_all

    # Get random words
    words = Word.random_selection(count)

    # Create game words
    words.each do |word|
      game.game_words.create!(
        word: word,
        status: "active"
      )
    end
  end

  def switch_team
    new_team = game.current_team == "red" ? "blue" : "red"
    game.update!(current_team: new_team)
  end
end
