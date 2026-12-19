class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?

  allow_browser versions: :modern
  stale_when_importmap_changes

  protected

  def after_sign_in_path_for(_resource)
    mypage_path
  end

  def after_sign_out_path_for(_resource_or_scope)
    root_path
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :name, :location_latitude, :location_longitude ])
    devise_parameter_sanitizer.permit(
      :account_update,
      keys: [ :name, :location_code, :location_latitude, :location_longitude ]
    )
  end
end
