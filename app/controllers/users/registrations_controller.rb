require "securerandom"

module Users
  class RegistrationsController < Devise::RegistrationsController
    protected

    def build_resource(sign_up_params = nil)
      super.tap do |resource|
        next unless sign_up_params

        latitude_input = sign_up_params[:location_latitude]
        longitude_input = sign_up_params[:location_longitude]
        next if latitude_input.blank? && longitude_input.blank?

        begin
          latitude = Float(latitude_input)
          longitude = Float(longitude_input)
        rescue ArgumentError, TypeError
          resource.location_coordinates_invalid = true
          next
        end

        unless valid_coordinates?(latitude, longitude)
          resource.location_coordinates_invalid = true
          next
        end

        resource.location_code = SecureRandom.hex(10)
        resource.location_latitude = latitude.round(3)
        resource.location_longitude = longitude.round(3)
        resource.location_name = "現在地"
      end
    end
    def update_resource(resource, params)
      if params.key?(:location_code)
        if params[:location_code].blank?
          params = params.to_h.with_indifferent_access.merge(
            location_code: nil,
            location_latitude: nil,
            location_longitude: nil,
            location_name: nil
          )
        elsif unresolved_legacy_location?(resource, params)
          # Keep old location entries so unrelated account details can still be updated.
        else
          latitude = Float(params[:location_latitude])
          longitude = Float(params[:location_longitude])
          unless valid_coordinates?(latitude, longitude)
            resource.errors.add(:location_code, "位置情報を取得してから保存してください。")
            return false
          end

          latitude = latitude.round(3)
          longitude = longitude.round(3)
          location_code = if resource.location_code.present? &&
                             resource.location_latitude&.to_f == latitude &&
                             resource.location_longitude&.to_f == longitude
            resource.location_code
          else
            SecureRandom.hex(10)
          end
          params = params.to_h.with_indifferent_access.merge(
            location_code: location_code,
            location_latitude: latitude,
            location_longitude: longitude,
            location_name: "現在地"
          )
        end
      end

      super
    rescue ArgumentError, TypeError
      resource.errors.add(:location_code, "位置情報を取得してから保存してください。")
      false
    end

    def valid_coordinates?(latitude, longitude)
      latitude.finite? && longitude.finite? &&
        (-90..90).cover?(latitude) && (-180..180).cover?(longitude)
    end

    def unresolved_legacy_location?(resource, params)
      params[:location_code] == resource.location_code &&
        resource.location_latitude.blank? && resource.location_longitude.blank? &&
        params[:location_latitude].blank? && params[:location_longitude].blank?
    end

    def after_update_path_for(_resource)
      mypage_path
    end
  end
end
