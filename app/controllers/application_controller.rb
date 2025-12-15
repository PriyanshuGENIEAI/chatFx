class ApplicationController < ActionController::Base
  before_action :ensure_database_connection

  private

  def ensure_database_connection
    ActiveRecord::Base.connection.verify! unless ActiveRecord::Base.connection.active?
  end
  include AllowBrowser, Authentication, Authorization, BlockBannedRequests, SetCurrentRequest, SetPlatform, TrackedRoomVisit, VersionHeaders
  include Turbo::Streams::Broadcasts, Turbo::Streams::StreamName
end
