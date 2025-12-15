class VideoCallsController < ApplicationController
  before_action :require_login
  def show
    response.headers['Cache-Control'] = 'no-cache, no-store, must-revalidate'
    response.headers['Pragma'] = 'no-cache'
    response.headers['Expires'] = '0'
    Rails.logger.info "Attempting to find Room with ID: #{params[:room_id]}"
    Rails.logger.info "Database connected? #{ActiveRecord::Base.connection.active?}"

    @room = Room.find_by(id: params[:room_id])

    if @room.nil?
      Rails.logger.error "Room with ID: #{params[:room_id]} was not found."
    else
      Rails.logger.info "Successfully found Room: #{@room.name}"
    end

    if @room.nil?
      redirect_to root_path, alert: "Room not found."
      return
    end
    @video_call_room_name = "ChatFx-#{@room.id}-#{SecureRandom.uuid}"
  end
end
