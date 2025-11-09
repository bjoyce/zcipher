module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_session_id

    def connect
      self.current_session_id = request.session[:player_session_id] || SecureRandom.uuid
    end
  end
end
