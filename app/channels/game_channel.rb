class GameChannel < ApplicationCable::Channel
  def subscribed
    return reject unless params[:game_id].present?

    game = Game.find_by(id: params[:game_id])
    return reject unless game

    stream_for game
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def receive(data)
    # Handle incoming messages from clients if needed
    case data["action"]
    when "ping"
      # Keep connection alive
      transmit({ type: "pong" })
    end
  end
end
