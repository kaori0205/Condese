class AddLocationCoordinatesToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :location_latitude, :decimal, precision: 10, scale: 6
    add_column :users, :location_longitude, :decimal, precision: 10, scale: 6
    add_column :users, :location_name, :string
  end
end
