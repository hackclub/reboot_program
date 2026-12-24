# Session lookup for the API.
class Api::V1::AuthController < ApplicationController
  before_action :authenticate_user!

  # GET /api/v1/auth/me
  # Returns the current authenticated user.
  def me
    render json: {
      user: {
        id: current_user.id,
        email: current_user.email,
        slack_username: current_user.slack_username
      }
    }
  end
end
