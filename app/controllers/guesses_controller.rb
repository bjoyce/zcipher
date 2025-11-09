class GuessesController < ApplicationController
  before_action :ensure_session_id

  def create
    @game = Game.find(params[:game_id])
    @player = @game.players.find_by(session_id: session[:player_session_id])

    unless @player
      render json: { error: "Player not found" }, status: :unauthorized
      return
    end

    unless @player.can_guess?
      render json: { error: "You cannot guess right now" }, status: :forbidden
      return
    end

    if @game.turn_expired?
      render json: { error: "Turn has expired" }, status: :unprocessable_entity
      return
    end

    guess_text = params[:text]&.strip

    if guess_text.blank?
      render json: { error: "Guess cannot be blank" }, status: :unprocessable_entity
      return
    end

    # Process the guess
    result = GuessService.new(@game, @player).process_guess(guess_text)

    # Broadcast to all players
    GameChannel.broadcast_to(@game, {
      type: result[:correct] ? "correct_guess" : "incorrect_guess",
      guess: {
        player_id: @player.id,
        player_name: @player.name,
        text: guess_text,
        correct: result[:correct],
        word: result[:word],
        difficulty: result[:difficulty],
        points_awarded: result[:points_awarded]
      },
      game: {
        red_score: @game.red_score,
        blue_score: @game.blue_score,
        time_remaining: @game.time_remaining
      },
      player_score: @player.score
    })

    render json: result
  end

  private

  def ensure_session_id
    session[:player_session_id] ||= SecureRandom.uuid
  end
end
