module Users
  class RegistrationsController < Devise::RegistrationsController
    protected

    def after_update_path_for(_resource)
      mypage_path
    end
  end
end
