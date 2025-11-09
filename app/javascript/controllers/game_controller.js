import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["timer", "redScore", "blueScore", "playerScore", "guessInput", "guessForm", "guessStatus", "guessList", "wordList", "playerGuessesTable"]
  static values = {
    gameId: Number,
    playerId: Number,
    isClueGiver: Boolean,
    time: Number
  }
  
  connect() {
    console.log("Game controller connected")
    console.log("Game ID:", this.gameIdValue)
    console.log("Player ID:", this.playerIdValue)
    console.log("Element:", this.element)
    console.log("Data attributes:", this.element.dataset)
    
    // Only set up WebSocket and timer if we have a valid game ID
    if (this.gameIdValue && this.gameIdValue > 0) {
      this.setupWebSocket()
      this.startTimer()
    } else {
      console.warn("No valid game ID found, skipping WebSocket and timer setup")
    }
    
    // Set up keyboard shortcut for guess input (Enter key)
    if (this.hasGuessInputTarget) {
      this.guessInputTarget.addEventListener('keypress', (e) => {
        if (e.key === 'Enter') {
          e.preventDefault()
          const form = this.guessInputTarget.closest('form')
          if (form) {
            form.dispatchEvent(new Event('submit', { bubbles: true, cancelable: true }))
          }
        }
      })
    }
  }
  
  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    if (this.timerInterval) {
      clearInterval(this.timerInterval)
    }
  }
  
  setupWebSocket() {
    const consumer = createConsumer()
    
    this.subscription = consumer.subscriptions.create(
      { channel: "GameChannel", game_id: this.gameIdValue },
      {
        connected: () => {
          console.log("Connected to game channel")
        },
        
        disconnected: () => {
          console.log("Disconnected from game channel")
        },
        
        received: (data) => {
          console.log("Received:", data)
          this.handleWebSocketMessage(data)
        }
      }
    )
  }
  
  handleWebSocketMessage(data) {
    switch(data.type) {
      case 'player_joined':
        // Reload page to show new player
        window.location.reload()
        break
        
      case 'game_started':
        // Reload page to show game started
        window.location.reload()
        break
        
      case 'turn_started':
        // Reload page for new turn
        window.location.reload()
        break
        
      case 'turn_ended':
        // Reload page to show round summary
        window.location.reload()
        break
        
      case 'correct_guess':
        this.handleCorrectGuess(data)
        break
        
      case 'incorrect_guess':
        this.handleIncorrectGuess(data)
        break
        
      case 'game_ended':
        // Reload to show final scores
        window.location.reload()
        break
    }
  }
  
  handleCorrectGuess(data) {
    // Update scores
    if (this.hasRedScoreTarget) {
      this.redScoreTarget.textContent = data.game.red_score
    }
    if (this.hasBlueScoreTarget) {
      this.blueScoreTarget.textContent = data.game.blue_score
    }
    
    // Update player score if it's their guess
    if (this.hasPlayerScoreTarget && data.player_score) {
      this.playerScoreTarget.textContent = data.player_score
    }
    
    // Show success message
    if (this.hasGuessStatusTarget) {
      const points = data.guess.points_awarded || 1
      const pointText = points === 1 ? 'point' : 'points'
      this.guessStatusTarget.textContent = `✓ Correct! "${data.guess.word}" (+${points} ${pointText}) guessed by ${data.guess.player_name}!`
      this.guessStatusTarget.className = "text-center text-lg text-green-400 font-bold"
      setTimeout(() => {
        this.guessStatusTarget.textContent = ""
      }, 3000)
    }
    
    // Add to guess list
    this.addGuessToList(data.guess.player_name, data.guess.text, true)
    
    // Add to player guesses table
    this.addGuessToPlayerTable(data.guess.player_id, data.guess.text, true, data.player_score)
    
    // Remove word from word list if clue giver
    if (this.isClueGiverValue && this.hasWordListTarget) {
      // Find and remove the guessed word
      const wordElements = this.wordListTarget.querySelectorAll('div')
      wordElements.forEach(el => {
        if (el.textContent.toLowerCase().trim() === data.guess.word.toLowerCase()) {
          el.style.opacity = '0.3'
          el.style.textDecoration = 'line-through'
        }
      })
    }
  }
  
  handleIncorrectGuess(data) {
    // Show incorrect message briefly
    if (this.hasGuessStatusTarget) {
      this.guessStatusTarget.textContent = `✗ "${data.guess.text}" is not correct`
      this.guessStatusTarget.className = "text-center text-lg text-red-400"
      setTimeout(() => {
        this.guessStatusTarget.textContent = ""
      }, 2000)
    }
    
    // Add to guess list
    this.addGuessToList(data.guess.player_name, data.guess.text, false)
    
    // Add to player guesses table
    this.addGuessToPlayerTable(data.guess.player_id, data.guess.text, false, null)
  }
  
  addGuessToList(playerName, text, correct) {
    if (!this.hasGuessListTarget) return
    
    const guessDiv = document.createElement('div')
    guessDiv.className = `text-sm ${correct ? 'text-green-400' : 'text-gray-400'}`
    guessDiv.innerHTML = `<strong>${playerName}:</strong> ${text} ${correct ? '✓' : ''}`
    
    this.guessListTarget.insertBefore(guessDiv, this.guessListTarget.firstChild)
    
    // Keep only last 20 guesses
    while (this.guessListTarget.children.length > 20) {
      this.guessListTarget.removeChild(this.guessListTarget.lastChild)
    }
  }
  
  addGuessToPlayerTable(playerId, text, correct, playerScore) {
    if (!this.hasPlayerGuessesTableTarget) return
    
    // Find the player's row
    const playerGuessesContainer = document.querySelector(`[data-player-guesses="${playerId}"]`)
    if (!playerGuessesContainer) return
    
    // Remove "No guesses yet" message if it exists
    const noGuessesMsg = playerGuessesContainer.querySelector('.italic')
    if (noGuessesMsg) {
      noGuessesMsg.remove()
    }
    
    // Create guess badge
    const guessBadge = document.createElement('span')
    guessBadge.className = `px-3 py-1 rounded-full text-sm ${correct ? 'bg-green-700 text-green-100 font-bold' : 'bg-gray-700 text-gray-300'}`
    guessBadge.textContent = `${text} ${correct ? '✓' : ''}`
    
    // Add to container
    playerGuessesContainer.appendChild(guessBadge)
    
    // Update player score if provided
    if (correct && playerScore !== null) {
      const scoreElement = document.querySelector(`[data-player-score="${playerId}"]`)
      if (scoreElement) {
        scoreElement.textContent = `Score: ${playerScore}`
      }
    }
  }
  
  startTimer() {
    if (!this.hasTimerTarget) return
    
    let timeRemaining = this.timeValue
    
    // Don't start timer if time is 0 or negative (game not in progress)
    if (timeRemaining <= 0) return
    
    this.timerInterval = setInterval(() => {
      timeRemaining--
      
      if (timeRemaining >= 0) {
        this.timerTarget.textContent = `${timeRemaining}s`
        
        // Add visual warning when time is running out
        if (timeRemaining < 10) {
          this.timerTarget.className = "text-5xl font-bold text-red-500 animate-pulse"
        } else {
          this.timerTarget.className = "text-5xl font-bold text-white"
        }
      } else {
        // Time's up - stop timer and show message
        clearInterval(this.timerInterval)
        this.timerTarget.textContent = "Time's Up!"
        this.timerTarget.className = "text-5xl font-bold text-red-500"
        
        // Disable guess input if available
        if (this.hasGuessInputTarget) {
          this.guessInputTarget.disabled = true
          this.guessInputTarget.placeholder = "Turn ended - loading summary..."
        }
        
        // Trigger next_turn to show summary
        this.triggerNextTurn()
      }
    }, 1000)
  }
  
  submitGuess(event) {
    event.preventDefault()
    event.stopPropagation()
    
    if (!this.hasGuessInputTarget) return
    
    const guessText = this.guessInputTarget.value.trim()
    
    if (!guessText) return
    
    // Check if we have a valid game ID
    if (!this.gameIdValue || this.gameIdValue === 0) {
      console.error("Invalid game ID:", this.gameIdValue)
      if (this.hasGuessStatusTarget) {
        this.guessStatusTarget.textContent = "Error: Invalid game ID"
        this.guessStatusTarget.className = "text-center text-lg text-red-400"
      }
      return
    }
    
    console.log("Submitting guess:", guessText, "for game:", this.gameIdValue)
    
    // Disable input while submitting
    const submitButton = event.target.querySelector('button[type="submit"]')
    if (submitButton) submitButton.disabled = true
    this.guessInputTarget.disabled = true
    
    // Get CSRF token
    const token = document.querySelector('meta[name="csrf-token"]').content
    
    // Submit guess
    fetch('/guesses', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-CSRF-Token': token
      },
      body: JSON.stringify({
        game_id: this.gameIdValue,
        text: guessText
      })
    })
    .then(response => response.json())
    .then(data => {
      // Clear input
      this.guessInputTarget.value = ""
      
      // Re-enable input
      if (submitButton) submitButton.disabled = false
      this.guessInputTarget.disabled = false
      
      // Focus back on input for quick typing
      this.guessInputTarget.focus()
      
      // The WebSocket will handle displaying the result
    })
    .catch(error => {
      console.error('Error submitting guess:', error)
      
      // Re-enable input
      if (submitButton) submitButton.disabled = false
      this.guessInputTarget.disabled = false
      
      if (this.hasGuessStatusTarget) {
        this.guessStatusTarget.textContent = "Error submitting guess"
        this.guessStatusTarget.className = "text-center text-lg text-red-400"
      }
    })
  }
  
  triggerNextTurn() {
    // Get CSRF token
    const token = document.querySelector('meta[name="csrf-token"]').content
    
    // Trigger next turn (which will show summary or start next turn)
    fetch(`/games/${this.gameIdValue}/next_turn`, {
      method: 'POST',
      headers: {
        'X-CSRF-Token': token
      }
    })
    .then(() => {
      // Page will reload via WebSocket message
    })
    .catch(error => {
      console.error('Error triggering next turn:', error)
      // Fallback: reload page after a delay
      setTimeout(() => window.location.reload(), 2000)
    })
  }
}

