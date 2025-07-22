class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email])

    if user&.authenticate(params[:password])
      user.update(failed_attempts: 0) # Reset fails on success
      session[:user_id] = user.id     # Set session!
      flash[:notice] = "Welcome back, genius."
      redirect_to dashboard_path       # Or whatever your logged-in homepage is
    else
      if user
        user.increment!(:failed_attempts)
        flash.now[:alert] = sarcastic_message(user.failed_attempts)
      else
        flash.now[:alert] = "Nice try. There's no account with that email."
      end
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session[:user_id] = nil
    flash[:notice] = "Logged out. You’ll be back… maybe."
    redirect_to login_path
  end

  private

  def sarcastic_message(attempts)
  messages = [
    "Wrong. But hey, at least you tried. 🙄",
    "Still wrong. Are you even trying? 😏",
    "Do you need help remembering your own password? 😅",
    "Maybe ask your cat for help next time. 🐱",
    "You know this isn’t a guessing game, right? 🎲",
    "At this point, you're just embarrassing yourself. 😬",
    "Try 'password123' — maybe you're that predictable. 😜",
    "Are your fingers broken, or...? 🤔",
    "Should I call tech support for you? 📞",
    "Seriously, how do you even tie your shoes in the morning? 👟",
    "I'm running out of sarcasm. Please get it right. 😒",
  ]

  messages[(attempts - 1) % messages.length]
    end
  end

