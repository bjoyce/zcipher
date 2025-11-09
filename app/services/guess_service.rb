class GuessService
  attr_reader :game, :player

  def initialize(game, player)
    @game = game
    @player = player
  end

  def process_guess(guess_text)
    normalized_guess = normalize_text(guess_text)

    # Find matching word from active words
    matching_game_word = find_matching_word(normalized_guess)

    # Create guess record
    guess = game.guesses.create!(
      player: player,
      text: guess_text,
      correct: matching_game_word.present?,
      round: game.current_round
    )

    if matching_game_word
      # Mark word as guessed
      matching_game_word.mark_guessed!(player)

      # Calculate points based on difficulty
      points = calculate_points(matching_game_word.word)

      # Award points
      award_points(points)

      {
        correct: true,
        word: matching_game_word.word.text,
        difficulty: matching_game_word.word.difficulty,
        points_awarded: points,
        player_score: player.score,
        team_score: team_score
      }
    else
      {
        correct: false,
        word: nil,
        points_awarded: 0
      }
    end
  end

  private

  def normalize_text(text)
    text.strip.downcase
  end

  def find_matching_word(normalized_guess)
    game.active_words.find do |game_word|
      normalize_text(game_word.word.text) == normalized_guess
    end
  end

  def calculate_points(word)
    # Points based on difficulty: 1 = 1pt, 2 = 2pts, 3 = 3pts
    word.difficulty || 1
  end

  def award_points(points)
    # Award points to player
    player.increment!(:score, points)

    # Award points to team
    if player.team == "red"
      game.increment!(:red_score, points)
    else
      game.increment!(:blue_score, points)
    end
  end

  def team_score
    player.team == "red" ? game.red_score : game.blue_score
  end
end
