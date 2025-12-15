class HealthController < ApplicationController
  def show
    if ActiveRecord::Base.connection.active?
      render plain: "Database is connected."
    else
      render plain: "Database is not connected.", status: :internal_server_error
    end
  end
end
