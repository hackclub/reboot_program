# Serves frontend HTML pages.
class PagesController < ActionController::Base
  # Use the application layout
  layout "application"

  # GET /dev_login (development only)
  # Creates or finds a user and logs them in without OAuth.
  def dev_login
    unless Rails.env.development?
      head :not_found and return
    end

    user = User.first
    if user.nil?
      user = User.create!(
        email: "dev@example.com",
        provider: "dev",
        uid: SecureRandom.uuid,
        first_name: "Dev",
        last_name: "User",
        role: "user"
      )
    end

    session[:user_id] = user.id
    session[:jwt] = JwtService.encode(user_id: user.id)
    redirect_to projects_path, notice: "Signed in as #{user.email}"
  end

  # GET /
  # Redirects to projects if authenticated, renders signin otherwise.
  def home
    if session[:user_id]
      redirect_to projects_path
    else
      render :signin
    end
  end

  # GET /signin
  # Shows the signin page with HCA OAuth button.
  def signin
    # If already signed in, redirect to projects
    redirect_to projects_path if session[:user_id]
  end

  # GET /projects
  # Shows the user's projects. Requires authentication.
  def projects
    unless session[:user_id]
      redirect_to root_path and return
    end

    @current_user = User.find_by(id: session[:user_id])
    unless @current_user
      session.delete(:user_id)
      redirect_to root_path and return
    end

    @projects = @current_user.projects.order(created_at: :desc)
    @selected_project = @projects.find_by(id: params[:selected]) || @projects.first
  end

  # GET /shop
  # Shows the closed shop. Requires authentication.
  def shop
    require_auth or return
    @shop_items = ShopItem.where(status: [ "active", "in stock", "stock", nil, "" ]).order(:cost)
    @item_suggestions = @current_user.item_suggestions.order(created_at: :desc)
  end

  # GET /purchases
  # Shows the user's purchases. Requires authentication.
  def purchases
    require_auth or return
    @orders = @current_user.shop_orders.includes(:shop_item).order(created_at: :desc)
  end

  # GET /faq
  # Shows the FAQ page. Requires authentication.
  def faq
    require_auth or return
  end

  # DELETE /signout
  # Signs out the user and redirects to signin.
  def signout
    session.delete(:user_id)
    session.delete(:jwt)
    redirect_to root_path, notice: "Signed out successfully"
  end

  private

  # Authenticates the user via session.
  # Redirects to signin if not authenticated.
  # @return [Boolean] true if authenticated
  def require_auth
    unless session[:user_id]
      redirect_to root_path
      return false
    end

    @current_user = User.find_by(id: session[:user_id])
    unless @current_user
      session.delete(:user_id)
      redirect_to root_path
      return false
    end

    true
  end
end
