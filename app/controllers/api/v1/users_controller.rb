class Api::V1::UsersController < ApplicationController
  before_action :set_user, only: [:statistics]

  # GET /api/v1/users/:id/statistics
  # Get aggregate statistics for a user
  def statistics
    service = UserStatisticsService.new(@user)
    render json: service.aggregate_statistics, status: :ok
  end

  private

  def set_user
    @user = User.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render json: { error: 'User not found' }, status: :not_found
  end
end
