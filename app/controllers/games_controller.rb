class GamesController < ApplicationController
  before_action :set_game, only: [ :show, :join, :start, :next_turn, :end_game ]
  before_action :ensure_session_id

  def index
    @games = Game.waiting.order(created_at: :desc)
  end

  def show
    @current_player = @game.players.find_by(session_id: session[:player_session_id])

    unless @current_player
      redirect_to join_game_path(@game), alert: "Please join the game first"
      return
    end

    @red_team = @game.red_team_players
    @blue_team = @game.blue_team_players
    @active_words = @game.active_words if @current_player.is_clue_giver
    @recent_guesses = @game.guesses.where(round: @game.current_round).recent.limit(10).includes(:player)
  end

  def new
    @game = Game.new
  end

  def create
    @game = Game.new(game_params)

    if @game.save
      redirect_to game_path(@game), notice: "Game created! Share code: #{@game.room_code}"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def join_by_code
    # Show form to enter game code
  end

  def find_by_code
    @game = Game.find_by(room_code: params[:room_code]&.upcase)

    if @game
      redirect_to join_game_path(@game)
    else
      redirect_to join_by_code_games_path, alert: "Game not found with code: #{params[:room_code]}"
    end
  end

  def join
    @game = Game.find(params[:id])
    @player = @game.players.find_or_initialize_by(session_id: session[:player_session_id])

    if @player.new_record?
      @player.name = params[:player_name] || "Player #{@game.players.count + 1}"
      @player.save
    end

    if request.post?
      if params[:team].present? && @player.update(team: params[:team])
        GameChannel.broadcast_to(@game, {
          type: "player_joined",
          player: player_data(@player)
        })
        redirect_to game_path(@game), notice: "Joined #{params[:team]} team!"
      else
        render :join, status: :unprocessable_entity
      end
    end
  end

  def start
    if @game.status != "waiting"
      redirect_to game_path(@game), alert: "Game already started"
      return
    end

    # Check if we have players on both teams
    if @game.red_team_players.empty? || @game.blue_team_players.empty?
      redirect_to game_path(@game), alert: "Need players on both teams to start"
      return
    end

    GameService.new(@game).start_game

    GameChannel.broadcast_to(@game, {
      type: "game_started",
      game: game_data(@game)
    })

    redirect_to game_path(@game), notice: "Game started!"
  end

  def next_turn
    game_service = GameService.new(@game)

    if @game.status == "in_progress"
      # End current turn and show summary
      game_service.end_turn
      summary = game_service.get_turn_summary

      GameChannel.broadcast_to(@game, {
        type: "turn_ended",
        summary: summary,
        game: game_data(@game)
      })
    elsif @game.status == "round_summary"
      # Only start next turn if explicitly requested via button (not automatic from timer)
      if params[:start_next].present?
        # Start next turn
        game_service.start_next_turn

        GameChannel.broadcast_to(@game, {
          type: "turn_started",
          game: game_data(@game)
        })
      else
        # If we're already showing summary, don't do anything
        # This prevents multiple timer expiration calls from auto-starting next turn
        redirect_to game_path(@game)
        return
      end
    else
      redirect_to game_path(@game), alert: "Invalid game state"
      return
    end

    redirect_to game_path(@game)
  end

  def end_game
    @game.update(status: "completed")

    GameChannel.broadcast_to(@game, {
      type: "game_ended",
      game: game_data(@game)
    })

    redirect_to game_path(@game), notice: "Game ended!"
  end

  private

  def set_game
    @game = Game.find(params[:id])
  end

  def game_params
    return {} unless params[:game].present?
    params.require(:game).permit(:turn_duration)
  end

  def ensure_session_id
    session[:player_session_id] ||= SecureRandom.uuid
  end

  def player_data(player)
    {
      id: player.id,
      name: player.name,
      team: player.team,
      score: player.score,
      is_clue_giver: player.is_clue_giver
    }
  end

  def game_data(game)
    {
      id: game.id,
      status: game.status,
      current_team: game.current_team,
      current_round: game.current_round,
      red_score: game.red_score,
      blue_score: game.blue_score,
      time_remaining: game.time_remaining,
      clue_giver_id: game.current_clue_giver&.id
    }
  end
end
